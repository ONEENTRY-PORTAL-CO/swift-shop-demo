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

@MainActor
final class UserViewModel: ObservableObject {
    @Published private(set) var user: User
    @Published private(set) var loading = false
    
    init(_ user: User) {
        self.user = user
    }
    
    func logout() async {
        loading = true
        
        do {
            try await AuthService.shared.logout()
            
            NotificationCenter.default.post(
                name: UserViewModel.didLogoutNotification,
                object: nil
            )
        } catch {
            Toast.shared.present(
                title: error.localizedDescription,
                symbol: "door.garage.open.trianglebadge.exclamationmark",
                tint: .red
            )
        }
        
        loading = false
    }
}

extension UserViewModel {
    static let didLogoutNotification = Notification.Name("UserViewModel.didLogoutNotification")
}
