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
import Combine
import FirebaseMessaging

@MainActor
final class RegistrationViewModel: PhoneViewModel {
    @Published var email = ""
    @Published var password = ""
    @Published var confirmation = ""
    @Published var name = ""
    @Published var address = ""
    
    @Published var navigate = false
    
    @Published private(set) var localizations: [String : String] = [:]
    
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
            
            let langCode = Locale.selected.identifier
            try await AuthService.shared.signUp(marker: "email", form: "reg", langCode: langCode) {
                AuthDataContainer {
                    AuthData(marker: "email_reg", value: email)
                    AuthData(marker: "password_reg", value: password)
                }
                
                FormDataContainer {
                    FormData(marker: "email_notifications", value: email)
                    FormData(marker: "phone_reg", value: unformattedPhone)
                    FormData(marker: "name_reg", value: name)
                    
                    if !address.isEmpty {
                        FormData(marker: "address_reg", value: address)
                    }
                }
                
                NotificationData(
                    email: email,
                    phonePush: phonePush,
                    phoneSMS: unformattedPhone
                )
            }
            
            let provider = try? await AuthService.shared.provider(with: "email", langCode: langCode)
            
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
    
    func fetchLocalizations() async {
        do {
            let langCode = Locale.selected.identifier
            let attributes = try await AttributesService.shared.attributes(
                from: "reg",
                langCode: langCode
            )
            
            let localizations: [(String, String)] = attributes.compactMap {
                guard let title = $0.localizeInfos?.title else { return nil }
                
                return ($0.marker, title)
            }
            
            self.localizations = .init(uniqueKeysWithValues: localizations)
            
        } catch {
            SwiftyBeaver.error(error.localizedDescription)
            
            Toast.shared.present(
                title: error.localizedDescription,
                symbol: "exclamationmark.shield",
                tint: .red
            )
        }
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
