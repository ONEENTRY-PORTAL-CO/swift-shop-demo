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
    
    @Published private(set) var phoneValidator = false
    @Published private(set) var emailValidator = false
    @Published private(set) var passwordValidator = false
    @Published private(set) var confirmationValidator = false
    @Published private(set) var nameValidator = false
    @Published private(set) var surnameValidator = false
    
    private var cancellable: Set<AnyCancellable> = []
    
    init() {
        super.init()
        
        phoneValidatorPublisher
            .assign(to: \.phoneValidator, on: self)
            .store(in: &cancellable)
        
        emailValidatorPublisher
            .assign(to: \.emailValidator, on: self)
            .store(in: &cancellable)
        
        passwordValidatorPublisher
            .assign(to: \.passwordValidator, on: self)
            .store(in: &cancellable)
        
        confirmationValidatorPublisher
            .assign(to: \.confirmationValidator, on: self)
            .store(in: &cancellable)
        
        nameValidatorPublisher
            .assign(to: \.nameValidator, on: self)
            .store(in: &cancellable)
        
        surnameValidatorPublisher
            .assign(to: \.surnameValidator, on: self)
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
    var phoneValidatorPublisher: AnyPublisher<Bool, Never> {
        $phone
            .debounce(for: 0.2, scheduler: RunLoop.main)
            .compactMap { $0 }
            .map {
                let phone = "\($0)"
                let quantity = (10...15).contains(phone.count)
                let format = phone.isValidEmail
                
                return quantity && format
            }
            .eraseToAnyPublisher()
    }
    
    var emailValidatorPublisher: AnyPublisher<Bool, Never> {
        $email
            .debounce(for: 0.2, scheduler: RunLoop.main)
            .map(\.isValidEmail)
            .eraseToAnyPublisher()
    }
    
    var passwordValidatorPublisher: AnyPublisher<Bool, Never> {
        $password
            .debounce(for: 0.2, scheduler: RunLoop.main)
            .map { $0.count >= 6 && $0 == self.confirmation }
            .eraseToAnyPublisher()
    }
    
    var confirmationValidatorPublisher: AnyPublisher<Bool, Never> {
        $confirmation
            .debounce(for: 0.2, scheduler: RunLoop.main)
            .map { $0 == self.password }
            .eraseToAnyPublisher()
    }
    
    var nameValidatorPublisher: AnyPublisher<Bool, Never> {
        $name
            .debounce(for: 0.2, scheduler: RunLoop.main)
            .map { !$0.isEmpty }
            .eraseToAnyPublisher()
    }
    
    var surnameValidatorPublisher: AnyPublisher<Bool, Never> {
        $surname
            .debounce(for: 0.2, scheduler: RunLoop.main)
            .map { !$0.isEmpty }
            .eraseToAnyPublisher()
    }
}

extension RegistrationViewModel {
    enum RegistrationError: String, LocalizedError, Sendable {
        case phoneNumberNotFound = "Phone number not found"
        
        var errorDescription: String? { rawValue }
    }
}
