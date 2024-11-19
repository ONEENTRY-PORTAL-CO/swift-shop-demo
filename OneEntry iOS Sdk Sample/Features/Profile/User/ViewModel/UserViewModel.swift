//
//  UserViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 29.07.2024.
//

import Foundation
import OneEntry
import SwiftyBeaver
import HMToasts
import FirebaseMessaging

@MainActor
final class UserViewModel: UserUpdatingViewModel {
    let socketTask: Task<Void, Never>
    
    override init(_ user: User) {
        socketTask = .detached {
            for await notification in EventsService.shared.notifications {
                let price = notification.product.attributes.price?.doubleValue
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
            try await AuthService.shared.logout()
        } catch {
            SwiftyBeaver.error(error)
            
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
            
            try await FormsService.shared.sendData(with: "remove_user", locale: langCode) {
                FormData(marker: "email", value: user.email)
            }
        } catch {
            SwiftyBeaver.error(error)
            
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
            
            async let statusInStock: () = service.subscribe(event: "catalog_event", product: id, locale: langCode)
            async let statusOutOfStock: () = service.subscribe(event: "status_out_of_stock", product: id, locale: langCode)
            async let price: () = service.subscribe(event: "product_price", product: id, locale: langCode)
            
            let _ = try await (statusInStock, statusOutOfStock, price)                        
        } catch {
            SwiftyBeaver.error("Failed to subscribe to the newsletter: \(error)")
        }
    }
    
    func unsubscribe(id: Int) async {
        do {
            let langCode = Locale.selected.identifier
            let service = EventsService.shared
            
            async let statusInStock: () = service.unsubscribe(event: "catalog_event", product: id, locale: langCode)
            async let statusOutOfStock: () = service.unsubscribe(event: "status_out_of_stock", product: id, locale: langCode)
            async let price: () = service.unsubscribe(event: "product_price", product: id, locale: langCode)
            
            let _ = try await (statusInStock, statusOutOfStock, price)
        } catch {
            SwiftyBeaver.error("Failed to unsubscribe to the newsletter: \(error)")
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
