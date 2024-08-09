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
    override init(_ user: User) {
        super.init(user)
        
        NotificationCenter.default
            .publisher(for: UserViewModel.productStatusSubscription)
            .compactMap { $0.object as? AnyProduct }
            .sink { [weak self] product in
                Task {
                    await self?.subscribe(to: product)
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
    
    func subscribe(to product: AnyProduct) async {
        do {
            try await EventsService.shared.setFCMToken(Messaging.messaging().token())
            try await EventsService.shared.subscribe(
                event: "product-receipt",
                product: product.id
            )
            
            Toast.shared.present(
                title: "Success",
                symbol: "bell.badge",
                tint: .green
            )
        } catch {
            SwiftyBeaver.error("Failed to subscribe to the newsletter: \(error)")
            
            Toast.shared.present(
                title: "Failed to subscribe",
                symbol: "bell.badge.slash",
                tint: .red
            )
        }
    }
}

extension UserViewModel {
    static let didLogoutNotification = Notification.Name("UserViewModel.didLogoutNotification")
    static let productStatusSubscription = Notification.Name("UserViewModel.productStatusSubscription")
    
    static func subscribe(to product: AnyProduct) {
        NotificationCenter.default.post(
            name: productStatusSubscription,
            object: product
        )
    }
}
