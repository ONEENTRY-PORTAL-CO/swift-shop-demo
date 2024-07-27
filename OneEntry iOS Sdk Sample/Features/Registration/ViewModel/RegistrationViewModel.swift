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
    @Published var email = "danilov985@icloud.com"
    @Published var password = "password"
    @Published var confirmation = "password"
    @Published var name = "name"
    @Published var surname = "surname"
    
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
        
        phoneValidatorPublisher
            .dropFirst()
            .map(\.?.rawValue)
            .assign(to: \.phoneFailureMessage, on: self)
            .store(in: &cancellable)
        
        emailValidatorPublisher
            .dropFirst()
            .map(\.?.rawValue)
            .assign(to: \.emailFailureMessage, on: self)
            .store(in: &cancellable)
        
        passwordValidatorPublisher
            .dropFirst()
            .map(\.?.rawValue)
            .assign(to: \.passwordFailureMessage, on: self)
            .store(in: &cancellable)
        
        confirmationValidatorPublisher
            .dropFirst()
            .map(\.?.rawValue)
            .assign(to: \.confirmationFailureMessage, on: self)
            .store(in: &cancellable)
        
        nameValidatorPublisher
            .dropFirst()
            .map(\.?.rawValue)
            .assign(to: \.nameFailureMessage, on: self)
            .store(in: &cancellable)
        
        surnameValidatorPublisher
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
        Publishers.CombineLatest(phoneValidatorPublisher, emailValidatorPublisher)
            .map { $0 == nil && $1 == nil}
            .eraseToAnyPublisher()
    }
    
    var passwordsValidatorPublishers: AnyPublisher<Bool, Never> {
        Publishers.CombineLatest(passwordValidatorPublisher, confirmationValidatorPublisher)
            .map { $0 == nil && $1 == nil}
            .eraseToAnyPublisher()
    }
    
    var contactsValidatorPublishers: AnyPublisher<Bool, Never> {
        Publishers.CombineLatest(nameValidatorPublisher, surnameValidatorPublisher)
            .map { $0 == nil && $1 == nil }
            .eraseToAnyPublisher()
    }
    
    // MARK: - Fields publishers
    var phoneValidatorPublisher: AnyPublisher<ValidatorMessage?, Never> {
        $phone
            .debounce(for: 0.4, scheduler: RunLoop.main)
            .removeDuplicates()
            .compactMap { $0 }
            .map {
                let phone = "\($0)"
                
                guard (10...15).contains(phone.count) else { return ValidatorMessage.phoneQuantity }
                guard phone.isValidPhone else { return ValidatorMessage.phoneFormat }
                
                return nil
            }
            .eraseToAnyPublisher()
    }
    
    var emailValidatorPublisher: AnyPublisher<ValidatorMessage?, Never> {
        $email
            .debounce(for: 0.4, scheduler: RunLoop.main)
            .removeDuplicates()
            .map {
                guard $0.isValidEmail else { return ValidatorMessage.emailFormat }
                
                return nil
            }
            .eraseToAnyPublisher()
    }
    
    var passwordValidatorPublisher: AnyPublisher<ValidatorMessage?, Never> {
        $password
            .debounce(for: 0.4, scheduler: RunLoop.main)
            .removeDuplicates()
            .map {
                guard $0.count >= 6 else { return ValidatorMessage.passwordQuantity }
                
                return nil
            }
            .eraseToAnyPublisher()
    }
    
    var confirmationValidatorPublisher: AnyPublisher<ValidatorMessage?, Never> {
        $confirmation
            .debounce(for: 0.4, scheduler: RunLoop.main)
            .removeDuplicates()
            .map {
                guard $0 == self.password else { return ValidatorMessage.confirmationPassword }
                
                return nil
            }
            .eraseToAnyPublisher()
    }
    
    var nameValidatorPublisher: AnyPublisher<ValidatorMessage?, Never> {
        $name
            .debounce(for: 0.4, scheduler: RunLoop.main)
            .removeDuplicates()
            .map {
                guard !$0.isEmpty else { return ValidatorMessage.emptyName }
                
                return nil
            }
            .eraseToAnyPublisher()
    }
    
    var surnameValidatorPublisher: AnyPublisher<ValidatorMessage?, Never> {
        $surname
            .debounce(for: 0.4, scheduler: RunLoop.main)
            .removeDuplicates()
            .map {
                guard !$0.isEmpty else { return ValidatorMessage.emptySurName }
                
                return nil
            }
            .eraseToAnyPublisher()
    }
}

extension RegistrationViewModel {
    enum RegistrationError: String, LocalizedError, Sendable {
        case phoneNumberNotFound = "Phone number not found"
        
        var errorDescription: String? { rawValue }
    }
    
    enum ValidatorMessage: String, LocalizedError {
        case passwordQuantity = "The password must be longer than 5 characters"
        case phoneQuantity = "The phone must be longer than 10 characters and shorter than 15"
        case phoneFormat = "Incorrect phone format"
        case emailFormat = "Incorrect email format"
        case confirmationPassword = "Passwords do not match"
        case emptyName = "The name should not be empty"
        case emptySurName = "The surname should not be empty"
        
        var errorDescription: String? { rawValue }
    }
}
