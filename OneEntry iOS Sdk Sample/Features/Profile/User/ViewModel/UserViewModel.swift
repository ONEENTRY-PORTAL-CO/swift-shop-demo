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
final class UserViewModel: UserUpdatingViewModel {    
    @Published private(set) var loading = false
           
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
}

extension UserViewModel {
    static let didLogoutNotification = Notification.Name("UserViewModel.didLogoutNotification")
}
