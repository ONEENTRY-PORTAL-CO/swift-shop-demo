//
//  RegistrationViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 20.07.2024.
//

import Foundation
import SwiftyBeaver
import HMToasts
import OneEntry

@MainActor
final class RegistrationViewModel: PhoneViewModel {
    @Published var email = "danilov985@icloud.com"
    @Published var password = "password"
    @Published var confirmation = "password"
    @Published var name = "name"
    @Published var surname = "surname"
        
    @Published var navigate = false
        
    @Published private(set) var loading = false
    @Published private(set) var codeLength = 6
    @Published private(set) var codeLifetime = 120
            
    func signUp() async {
        loading = true
        
        do {
            guard let phone else { throw RegistrationError.phoneNumberNotFound }
                                    
            // TODO: Удалить костыль в Xcode 16 Beta 4
            let email = email
            let formatted = "+\(phone)"
            let password = password
            let name = name
            let surname = surname
            
            try await AuthService.shared.signUp(marker: "email", form: "user", langCode: "en_US") {
                AuthDataContainer {
                    AuthData(marker: "login", value: email)
                    AuthData(marker: "password", value: password)
                }
                
                FormDataContainer {
                    FormData(marker: "email", value: email)
                    FormData(marker: "phone", value: formatted)
                    FormData(marker: "name", value: name)
                    FormData(marker: "surname", value: surname)
                }
                
                NotificationData(
                    email: email,
                    phonePush: [],
                    phoneSMS: formatted
                )
            }
            
            let provider = try? await AuthService.shared.provider(with: "email", langCode: "en_US")
            
            if let config = provider?.config {
                codeLifetime = config.systemCodeTlsSec
                codeLength = config.systemCodeLength
            }
            
            navigate = true
            
        } catch {
            SwiftyBeaver.error(error)
            
            Toast.shared.present(
                title: error.localizedDescription,
                symbol: "exclamationmark.shield",
                tint: .red
            )
        }
        
        loading = false
    }
}

extension RegistrationViewModel {
    enum RegistrationError: String, LocalizedError, Sendable {
        case phoneNumberNotFound = "Phone number not found"
                
        var errorDescription: String? { rawValue }
    }
}
