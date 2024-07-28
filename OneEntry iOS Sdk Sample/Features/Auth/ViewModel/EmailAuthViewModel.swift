//
//  EmailAuthViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 28.07.2024.
//

import Foundation
import OneEntry
import HMToasts
import SwiftyBeaver

@MainActor
final class EmailAuthViewModel: ObservableObject {
    @Published var email = "danilov985@icloud.com"
    @Published var password = "password"
    
    @Published private(set) var loading = false
    
    func signIn() async {
        loading = true
        
        do {
            try await AuthService.shared.auth("email") {
                AuthData(marker: "login", value: email)
                AuthData(marker: "password", value: password)
            }
            
            let user = try await AuthService.shared.user
            let decrypted = try User(from: user)
            
            Toast.shared.present(
                title: "Successful",
                symbol: "person.fill.checkmark.rtl",
                tint: .green
            )
            
            NotificationCenter.default.post(
                name: EmailAuthViewModel.didFinishAuthorization,
                object: decrypted
            )
                                    
        } catch {
            SwiftyBeaver.error(error)
            
            Toast.shared.present(
                title: error.localizedDescription.lowercased(),
                symbol: "person.fill.xmark.rtl",
                tint: .red
            )
        }
        
        loading = false
    }
}

extension EmailAuthViewModel {
    static let didFinishAuthorization = Notification.Name("didFinishAuthorization")        
}
