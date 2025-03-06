//
//  UserViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 29.07.2024.
//

import Foundation
import os.log
import HMToasts
import FirebaseMessaging

@preconcurrency import OneEntryShared
import OneEntryAuth
import OneEntryEvents
import OneEntryForm

@MainActor
final class UserViewModel: UserUpdatingViewModel {
    let socketTask: Task<Void, Error>
    
    override init(_ user: User) {
        socketTask = Task {
            for try await notification in EventsService.shared.notifications {
                let price = try? notification.product.attributes["price"]?.valueAsDouble()
                let status = notification.product.status
                let id = notification.product.id
                let object = (id, price, status)
                
                DispatchQueue.main.async {
                    NotificationCenter.default
                        .post(name: UserViewModel.productDidChanged, object: object)
                }
            }
        }
        
        super.init(user)
        
        NotificationCenter.default
            .publisher(for: UserViewModel.productSubscriptionNotification)
            .compactMap { $0.object as? Int }
            .sink { [weak self] identifier in
                Task {
                    await self?.subscribe(id: identifier)
                }
            }
            .store(in: &cancellable)
        
        NotificationCenter.default
            .publisher(for: UserViewModel.productUnSubscriptionNotification)
            .compactMap { $0.object as? Int }
            .sink { [weak self] identifier in
                Task {
                    await self?.unsubscribe(id: identifier)
                }
            }
            .store(in: &cancellable)
    }
    
    func logout() async {
        loading = true
        
        do {
            try await AuthProviderService.shared.logout()
        } catch {
            logger.error("\(error.localizedDescription)")
            
            Toast.shared.present(
                title: error.localizedDescription,
                symbol: "door.garage.open.trianglebadge.exclamationmark",
                tint: .red
            )
        }
        
        NotificationCenter.default.post(
            name: UserViewModel.didLogoutNotification,
            object: nil
        )
        
        loading = false
    }
    
    func delete() async {
        NotificationCenter.default.post(
            name: UserViewModel.didLogoutNotification,
            object: nil
        )
        
        do {
            let langCode = Locale.selected.identifier
                                                            
            try await FormsService.shared.sendData(formIdentifier: "remove_user") {
                Locale(langCode) {
                    FormData(marker: "email", attribute: AttributeValue(string: user.email))
                }
            }
        } catch {
            logger.error("\(error.localizedDescription)")
            
            Toast.shared.present(
                title: error.localizedDescription,
                symbol: "person.slash",
                tint: .red
            )
        }
    }
    
    func subscribe(id: Int) async {
        do {
            let langCode = Locale.selected.identifier
            let service = EventsService.shared
            
            async let statusInStock: () = service.subscribeToProduct(id: Int32(id), marker: "catalog_event", langCode: langCode)
            async let statusOutOfStock: () = service.subscribeToProduct(id: Int32(id), marker: "status_out_of_stock", langCode: langCode)
            async let price: () = service.subscribeToProduct(id: Int32(id), marker: "product_price", langCode: langCode)
            
            let _ = try await (statusInStock, statusOutOfStock, price)                        
        } catch {
            logger.error("Failed to subscribe to the newsletter: \(error)")
        }
    }
    
    func unsubscribe(id: Int) async {
        do {
            let langCode = Locale.selected.identifier
            let service = EventsService.shared
            
            async let statusInStock: () = service.unsubscribeFromProduct(id: Int32(id), marker: "catalog_event", langCode: langCode)
            async let statusOutOfStock: () = service.unsubscribeFromProduct(id: Int32(id), marker: "status_out_of_stock", langCode: langCode)
            async let price: () = service.unsubscribeFromProduct(id: Int32(id), marker: "product_price", langCode: langCode)
            
            let _ = try await (statusInStock, statusOutOfStock, price)
        } catch {
            logger.error("Failed to unsubscribe to the newsletter: \(error)")
        }
    }
}

extension UserViewModel {
    static let didLogoutNotification = Notification.Name("UserViewModel.didLogoutNotification")
    static let productSubscriptionNotification = Notification.Name("UserViewModel.productStatusSubscription")
    static let productUnSubscriptionNotification = Notification.Name("UserViewModel.productStatusUnSubscription")
    static let productDidChanged = Notification.Name("UserViewModel.productDidChanged")
    
    static func subscribe(to product: AnyProduct) {
        NotificationCenter.default.post(
            name: productSubscriptionNotification,
            object: product.id
        )
    }
    
    static func unsubscribe(from product: AnyProduct) {
        NotificationCenter.default.post(
            name: productUnSubscriptionNotification,
            object: product.id
        )
    }
}
