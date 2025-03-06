//
//  EmailAuthViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 28.07.2024.
//

import Foundation
import HMToasts
import Combine

import os.log

@preconcurrency import OneEntryShared
import OneEntryAuth

@MainActor
final class EmailAuthViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    
    @Published private(set) var loading = false
    @Published private(set) var isValid = false
    
    @Published private(set) var emailMessage: String?
    @Published private(set) var passwordMessage: String?
    
    let logger = Logger(subsystem: "OneEntry Shop", category: "email.auth")
    
    init() {
        $email
            .emailValidatorPublisher
            .dropFirst()
            .map(\.?.rawValue)
            .assign(to: &$emailMessage)
        
        $password
            .passwordValidatorPublisher
            .dropFirst()
            .map(\.?.rawValue)
            .assign(to: &$passwordMessage)
        
        Publishers.CombineLatest($emailMessage, $passwordMessage)
            .dropFirst()
            .map { $0 == nil && $1 == nil }
            .assign(to: &$isValid)
    }
    
    func signIn() async {
        loading = true
        
        do {
            let langCode = Locale.selected.identifier
            try await AuthProviderService.shared.auth(marker: "email") {
                AuthData(marker: "email_reg", value: email)
                AuthData(marker: "password_reg", value: password)
            }
            
            let user = try await UserService.shared.me(langCode: langCode)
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
            logger.error("\(error.localizedDescription)")
            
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
