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

@MainActor
final class RegistrationViewModel: PhoneViewModel {
    @Published var email = ""
    @Published var password = ""
    @Published var confirmation = ""
    @Published var name = ""
    @Published var surname = ""
    
    @Published var navigate = false
    
    @Published private(set) var loading = false
    @Published private(set) var codeLength = 6
    @Published private(set) var codeLifetime = 120
    
    @Published private(set) var phoneFailureMessage: String? = nil
    @Published private(set) var emailFailureMessage: String? = nil
    @Published private(set) var passwordFailureMessage: String? = nil
    @Published private(set) var confirmationFailureMessage: String? = nil
    @Published private(set) var nameFailureMessage: String? = nil
    @Published private(set) var surnameFailureMessage: String? = nil
    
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
        .assign(to: \.isValid, on: self)
        .store(in: &cancellable)
        
        $phone
            .phoneValidatorPublisher
            .dropFirst()
            .map(\.?.rawValue)
            .assign(to: \.phoneFailureMessage, on: self)
            .store(in: &cancellable)
        
        $email
            .emailValidatorPublisher
            .dropFirst()
            .map(\.?.rawValue)
            .assign(to: \.emailFailureMessage, on: self)
            .store(in: &cancellable)
        
        $password
            .passwordValidatorPublisher
            .dropFirst()
            .map(\.?.rawValue)
            .assign(to: \.passwordFailureMessage, on: self)
            .store(in: &cancellable)
        
        $confirmation
            .confirmationValidatorPublisher(self.password)
            .dropFirst()
            .map(\.?.rawValue)
            .assign(to: \.confirmationFailureMessage, on: self)
            .store(in: &cancellable)
        
        $name
            .nameValidatorPublisher
            .dropFirst()
            .map(\.?.rawValue)
            .assign(to: \.nameFailureMessage, on: self)
            .store(in: &cancellable)
        
        $surname
            .surnameValidatorPublisher
            .dropFirst()
            .map(\.?.rawValue)
            .assign(to: \.surnameFailureMessage, on: self)
            .store(in: &cancellable)
    }
    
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

private extension RegistrationViewModel {
    // MARK: - Grouped publishers
    var connectionsValidatorPublishers: AnyPublisher<Bool, Never> {
        Publishers.CombineLatest(
            $phone.phoneValidatorPublisher,
            $email.emailValidatorPublisher
        )
        .map { $0 == nil && $1 == nil}
        .eraseToAnyPublisher()
    }
    
    var passwordsValidatorPublishers: AnyPublisher<Bool, Never> {
        Publishers.CombineLatest(
            $password.passwordValidatorPublisher,
            $confirmation.confirmationValidatorPublisher(self.password)
        )
        .map { $0 == nil && $1 == nil}
        .eraseToAnyPublisher()
    }
    
    var contactsValidatorPublishers: AnyPublisher<Bool, Never> {
        Publishers.CombineLatest(
            $name.nameValidatorPublisher,
            $surname.surnameValidatorPublisher
        )
        .map { $0 == nil && $1 == nil }
        .eraseToAnyPublisher()
    }
}

extension RegistrationViewModel {
    enum RegistrationError: String, LocalizedError, Sendable {
        case phoneNumberNotFound = "Phone number not found"
        
        var errorDescription: String? { rawValue }
    }
}
