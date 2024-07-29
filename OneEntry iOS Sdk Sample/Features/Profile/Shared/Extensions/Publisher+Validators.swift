//
//  Publisher+Validators.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 29.07.2024.
//

import Foundation
import Combine

extension Published<Int?>.Publisher {
    var phoneValidatorPublisher: AnyPublisher<ValidatorMessage?, Never> {
        self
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
}

extension Published<String>.Publisher {
    var emailValidatorPublisher: AnyPublisher<ValidatorMessage?, Never> {
        self
            .debounce(for: 0.4, scheduler: RunLoop.main)
            .removeDuplicates()
            .map {
                guard $0.isValidEmail else { return ValidatorMessage.emailFormat }
                
                return nil
            }
            .eraseToAnyPublisher()
    }
    
    var passwordValidatorPublisher: AnyPublisher<ValidatorMessage?, Never> {
        self
            .debounce(for: 0.4, scheduler: RunLoop.main)
            .removeDuplicates()
            .map {
                guard $0.count >= 6 else { return ValidatorMessage.passwordQuantity }
                
                return nil
            }
            .eraseToAnyPublisher()
    }
    
    func confirmationValidatorPublisher(_ confirmation: String) -> AnyPublisher<ValidatorMessage?, Never> {
        self
            .debounce(for: 0.4, scheduler: RunLoop.main)
            .removeDuplicates()
            .map {
                guard $0 == confirmation else { return ValidatorMessage.confirmationPassword }
                
                return nil
            }
            .eraseToAnyPublisher()
    }
    
    var nameValidatorPublisher: AnyPublisher<ValidatorMessage?, Never> {
        self
            .debounce(for: 0.4, scheduler: RunLoop.main)
            .removeDuplicates()
            .map {
                guard !$0.isEmpty else { return ValidatorMessage.emptyName }
                
                return nil
            }
            .eraseToAnyPublisher()
    }
    
    var surnameValidatorPublisher: AnyPublisher<ValidatorMessage?, Never> {
        self
            .debounce(for: 0.4, scheduler: RunLoop.main)
            .removeDuplicates()
            .map {
                guard !$0.isEmpty else { return ValidatorMessage.emptySurName }
                
                return nil
            }
            .eraseToAnyPublisher()
    }
}

extension Published.Publisher {
    enum ValidatorMessage: String {
        case passwordQuantity = "The password must be longer than 5 characters"
        case phoneQuantity = "The phone must be longer than 10 characters and shorter than 15"
        case phoneFormat = "Incorrect phone format"
        case emailFormat = "Incorrect email format"
        case confirmationPassword = "Passwords do not match"
        case emptyName = "The name should not be empty"
        case emptySurName = "The surname should not be empty"
    }
}
