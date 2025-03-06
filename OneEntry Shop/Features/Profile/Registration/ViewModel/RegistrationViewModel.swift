//
//  RegistrationViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 20.07.2024.
//

import Foundation
import os.log
import HMToasts
import Combine
import FirebaseMessaging

@preconcurrency import OneEntryShared
import OneEntryAuth
import OneEntryForm

@MainActor
final class RegistrationViewModel: PhoneViewModel, LocalizationObject {
    @Published var email = ""
    @Published var password = ""
    @Published var confirmation = ""
    @Published var name = ""
    @Published var address = ""
    
    @Published var navigate = false
    @Published var localizations: [String : String] = [:]
    
    @Published private(set) var loading = false
    @Published private(set) var codeLength = 6
    @Published private(set) var codeLifetime = 120
    
    @Published private(set) var phoneFailureMessage: String? = nil
    @Published private(set) var emailFailureMessage: String? = nil
    @Published private(set) var passwordFailureMessage: String? = nil
    @Published private(set) var confirmationFailureMessage: String? = nil
    @Published private(set) var nameFailureMessage: String? = nil
    
    @Published private(set) var isValid = false
    
    private var cancellable: Set<AnyCancellable> = []
    private let logger = Logger(subsystem: "OneEntry Shop", category: "registration")
    
    init() {
        super.init()
                
        Publishers.CombineLatest3(
            connectionsValidatorPublishers,
            passwordsValidatorPublishers,
            contactsValidatorPublishers
        )
        .map { $0 && $1 && $2 }
        .assign(to: &$isValid)
        
        $formattedPhone
            .phoneValidatorPublisher
            .dropFirst()
            .map(\.?.rawValue)
            .assign(to: &$phoneFailureMessage)
        
        $email
            .emailValidatorPublisher
            .dropFirst()
            .map(\.?.rawValue)
            .assign(to: &$emailFailureMessage)
        
        $password
            .passwordValidatorPublisher
            .dropFirst()
            .map(\.?.rawValue)
            .assign(to: &$passwordFailureMessage)
        
        $confirmation
            .confirmationValidatorPublisher($password)
            .dropFirst()
            .map(\.?.rawValue)
            .assign(to: &$confirmationFailureMessage)
        
        $name
            .nameValidatorPublisher
            .dropFirst()
            .map(\.?.rawValue)
            .assign(to: &$nameFailureMessage)
    }
    
    func signUp() async {
        loading = true
        
        do {
            // Получение FCM токена, для отправки на сервер и рассылки пушей
            let token = try? await Messaging.messaging().token()
            let phonePush: [String] = if let token {
                [token]
            } else {
                []
            }
            
            let phone = unformattedPhone.isEmpty ? "+00000000000" : unformattedPhone
            
            let langCode = Locale.selected.identifier
            try await AuthProviderService.shared.signUp(marker: "email", formIdentifier: "reg", langCode: langCode) {
                AuthDataContainer {
                    AuthData(marker: "email_reg", value: email)
                    AuthData(marker: "password_reg", value: password)
                }
                
                FormDataContainer {
                    Locale(langCode) {
                        FormData(marker: "email_notifications", attribute: AttributeValue(string: email))
                        FormData(marker: "name_reg", attribute: AttributeValue(string: name))
                        
                        if !unformattedPhone.isEmpty {
                            FormData(marker: "phone_reg", attribute: AttributeValue(string: phone))
                        }
                        
                        if !address.isEmpty {
                            FormData(marker: "address_reg", attribute: AttributeValue(string: address))
                        }
                    }
                }
                
                NotificationData(
                    email: email,
                    phonePush: phonePush,
                    phoneSMS: phone
                )
            }
            
            let provider = try? await AuthProviderService.shared
                .userAuthProvider(marker: "email", langCode: langCode)
            
            if let config = provider?.config {
                codeLifetime = Int(config.systemCodeTlsSec)
                codeLength = Int(config.systemCodeLength)
            }
            
            navigate = true
            
        } catch {
            logger.error("\(error.localizedDescription)")
            
            Toast.shared.present(
                title: error.localizedDescription,
                symbol: "exclamationmark.shield",
                tint: .red
            )
        }
        
        loading = false
    }
}

private extension RegistrationViewModel {
    // MARK: - Grouped publishers
    var connectionsValidatorPublishers: AnyPublisher<Bool, Never> {
        Publishers.CombineLatest(
            $formattedPhone.phoneValidatorPublisher,
            $email.emailValidatorPublisher
        )
        .map { $0 == nil && $1 == nil}
        .eraseToAnyPublisher()
    }
    
    var passwordsValidatorPublishers: AnyPublisher<Bool, Never> {
        Publishers.CombineLatest(
            $password.passwordValidatorPublisher,
            $confirmation.confirmationValidatorPublisher($password)
        )
        .map { $0 == nil && $1 == nil}
        .eraseToAnyPublisher()
    }
    
    var contactsValidatorPublishers: AnyPublisher<Bool, Never> {
        $name.nameValidatorPublisher
            .map { $0 == nil }
            .eraseToAnyPublisher()
    }
}

extension RegistrationViewModel {
    enum RegistrationError: String, LocalizedError, Sendable {
        case phoneNumberNotFound = "Phone number not found"
        
        var errorDescription: String? { rawValue }
    }
}
