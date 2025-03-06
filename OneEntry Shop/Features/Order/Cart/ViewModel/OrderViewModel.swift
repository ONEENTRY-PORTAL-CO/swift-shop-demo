//
//  OrderViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 31.07.2024.
//

import Foundation
import os.log
import HMToasts
import UIKit
import Combine

@preconcurrency import OneEntryShared
import OneEntryAuth
import OneEntryCatalog

@MainActor
final class OrderViewModel: ObservableObject {
    @Published var date: Foundation.Date = .now
    @Published var address = ""
    @Published var time: Delivery.Time? = nil
    
    @Published private(set) var cart = Cart()
    @Published private(set) var delivery: Delivery?
    
    @Published private(set) var dateMessage: String?
    @Published private(set) var addressMessage: String?
    @Published private(set) var isValid: Bool = false
    @Published private(set) var isChanged = false
    
    private var cancellable: Set<AnyCancellable> = []
    private let logger = Logger(subsystem: "OneEntry Shop", category: "order")
    
    init() {
        $date
            .deliveryDateValidationPublisher
            .dropFirst()
            .map(\.?.rawValue)
            .assign(to: &$dateMessage)
        
        $address
            .addressValidatorPublisher
            .dropFirst()
            .map(\.?.rawValue)
            .assign(to: &$addressMessage)
        
        Publishers.CombineLatest(
            deliveryDateValidatorPublisher,
            deliveryAddressValidatorPublisher
        )
        .map { $0 && $1 }
        .assign(to: &$isValid)
        
        NotificationCenter.default
            .publisher(for: UserViewModel.productDidChanged)
            .compactMap { $0.object as? (id: Int, price: Double?, status: SocketEvent.ProductStatus) }
            .sink { [weak self] notification in
                self?.receive(notification)
            }
            .store(in: &cancellable)
        
        NotificationCenter.default
            .publisher(for: StripeViewModel.successPaymentNotification)
            .map { _ in Cart() }
            .assign(to: &$cart)
    }
    
    var order: PaymentOrder? {
        guard let time else { return nil }
        
        var cart = cart
        if let delivery {
            cart[delivery.asProduct] = 1
        }
        
        return .init(
            date: date,
            address: address,
            time: time,
            cart: cart
        )
    }
    
    func receive(_ notification: (id: Int, price: Double?, status: SocketEvent.ProductStatus)) {
        let key = cart.products.keys.first(where: { $0.id == notification.id })
        
        guard var key else { return }
        
        let quantity = cart[key]
        cart[key] = 0 // удаление старого продукта
        
        let identifier = notification.status.identifier
        let title = notification.status.info.title
        
        if let price = notification.price {
            key.price = price
        }
        
        if let title {
            let status = ProductStatus(id: identifier, title: title)
            
            if status == .available {
                cart[key] = quantity // если со статусом все в порядке, добавляем новый продукт
            }
        }
        
        isChanged = true
    }
    
    func fetch(replace: Bool = false) async {
        do {
            let langCode = Locale.selected.identifier
            let user = try await UserService.shared.me(langCode: langCode)
            let state = try user.state(type: User.State.self)
            let cart = state.cart ?? []
            
            let products = await withTaskGroup(of: (AnyProduct, Int)?.self, returning: [AnyProduct : Int].self) { group in
                for item in cart {
                    group.addTask {
                        let product = try? await CatalogService.shared.product(
                            id: Int32(item.id),
                            langCode: langCode
                        )
                        
                        guard let product, let any = AnyProduct(from: product) else { return nil }
                        
                        return (any, item.quantity)
                    }
                }
                
                var result: [AnyProduct : Int] = [:]
                for await item in group {
                    if let item {
                        result[item.0] = item.1
                    }
                }
                
                return result
            }
            
            if replace {
                self.cart.removeAll()
            }
                                    
            for (product, quantity) in products {
                self.cart[product] = quantity
            }
        } catch {
            logger.error("\(error.localizedDescription)")
        }
    }
    
    func save() async {
        guard isChanged else { return }
        
        do {
            let langCode = Locale.selected.identifier
            let user = try await UserService.shared.me(langCode: langCode)
            let state = try user.state(type: User.State.self)
            let cart = cart.map { User.State.Cart(id: $0.key.id, quantity: $0.value) }
            
            try await UserService.shared.update(
                formIdentifier: "reg",
                langCode: langCode,
                perform: {
                    State(User.State(favorites: state.favorites, cart: cart))
                }
            )
                                    
            isChanged = false
        } catch {
            logger.error("\(error.localizedDescription)")
        }
    }
}

extension OrderViewModel {
    var deliveryDateValidatorPublisher: AnyPublisher<Bool, Never> {
        Publishers.CombineLatest($date, $time)
            .map { $0 >= .now && $1 != nil}
            .eraseToAnyPublisher()
    }
    
    var deliveryAddressValidatorPublisher: AnyPublisher<Bool, Never> {
        Publishers.CombineLatest(
            $address.addressValidatorPublisher,
            $delivery
        )
        .map { $0 == nil && $1 != nil }
        .eraseToAnyPublisher()
    }
}

extension OrderViewModel {
    // MARK: - Working with products
    func addProduct(_ product: AnyProduct, notification: Bool = false) {
        if notification {
            let feedback = UINotificationFeedbackGenerator()
            feedback.notificationOccurred(.success)
            
            Toast.shared.present(
                title: "Successfully",
                symbol: "checkmark.seal",
                tint: .green
            )
        }
        
        cart[product] += 1
        
        isChanged = true
    }
    
    func removeProduct(_ product: AnyProduct) {
        cart[product] -= 1
        
        isChanged = true
    }
    
    func removeAll(_ product: AnyProduct) {
        cart[product] = 0
        
        isChanged = true
    }
    
    // MARK: - Delivery
    func fetchDeliveryDetails() async {
        do {
            /*
             MARK: OneEntry does not offer a delivery module.
             To get out of this situation, we added delivery to the product catalog.
             Let's use a filter, we will find it by SKU and convert it to a Swift model
             */
            let langCode = Locale.selected.identifier
            let products = try await CatalogService.shared
                .byPage(
                    url: "services",
                    langCode: langCode,
                    filter: {
                        ConditionBlock(
                            attributeMarker: "service_sku",
                            conditionMarker: .equals,
                            conditionValue: AttributeValue(string: "DW10")
                        )
                    }
                )
                        
            let product = products.items().first
            
            guard let product, let delivery = Delivery(from: product) else { throw OrderError.deliveryDetailsError }
            
            self.delivery = delivery            
        } catch {
            logger.error("\(error.localizedDescription)")
            Toast.shared.present(
                title: "Delivery information could not be uploaded",
                symbol: "truck.box",
                tint: .red
            )
        }
    }
}

extension OrderViewModel {
    enum OrderError: String, LocalizedError {
        case deliveryDetailsError = "Delivery information could not be uploaded"
        
        var errorDescription: String? { rawValue }
    }
}
