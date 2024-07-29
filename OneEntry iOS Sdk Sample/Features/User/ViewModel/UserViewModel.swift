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
    
    init(_ user: User) {
        self.user = user
    }
    
    func logout() async {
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
    }
}

extension UserViewModel {
    static let didLogoutNotification = Notification.Name("UserViewModel.didLogoutNotification")
}
