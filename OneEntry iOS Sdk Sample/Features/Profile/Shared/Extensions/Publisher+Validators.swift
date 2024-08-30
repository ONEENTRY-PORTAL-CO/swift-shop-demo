//
//  Publisher+Validators.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 29.07.2024.
//

import Foundation
import Combine

extension Published<Date>.Publisher {
    var deliveryDateValidationPublisher: AnyPublisher<ValidatorMessage?, Never> {
        self
            .receive(on: RunLoop.main)
            .removeDuplicates()
            .map { date -> ValidatorMessage? in
                guard date > .now else { return .incorrectDeliveryDate }
                
                return nil
            }
            .eraseToAnyPublisher()
    }
}

extension Published<Int?>.Publisher {
    var phoneValidatorPublisher: AnyPublisher<ValidatorMessage?, Never> {
        self
            .debounce(for: 0.4, scheduler: RunLoop.main)
            .removeDuplicates()
            .compactMap { $0 }
            .map { phone -> ValidatorMessage? in
                let phone = "\(phone)"
                
                guard (10...15).contains(phone.count) else { return .phoneQuantity }
                guard phone.isValidPhone else { return .phoneFormat }
                
                return nil
            }
            .eraseToAnyPublisher()
    }
}

extension Published<String>.Publisher {
    var addressValidatorPublisher: AnyPublisher<ValidatorMessage?, Never> {
        self
            .debounce(for: 0.4, scheduler: RunLoop.main)
            .removeDuplicates()
            .map { address -> ValidatorMessage? in
                guard !address.isEmpty else { return .incorrectDeliveryAddress }
                
                return nil
            }
            .eraseToAnyPublisher()
    }
    
    var emailValidatorPublisher: AnyPublisher<ValidatorMessage?, Never> {
        self
            .debounce(for: 0.4, scheduler: RunLoop.main)
            .removeDuplicates()
            .map { email -> ValidatorMessage? in
                guard email.isValidEmail else { return .emailFormat }
                
                return nil
            }
            .eraseToAnyPublisher()
    }
    
    var passwordValidatorPublisher: AnyPublisher<ValidatorMessage?, Never> {
        self
            .debounce(for: 0.4, scheduler: RunLoop.main)
            .removeDuplicates()
            .map { password -> ValidatorMessage? in
                guard password.count >= 6 else { return .passwordQuantity }
                
                return nil
            }
            .eraseToAnyPublisher()
    }
    
    func confirmationValidatorPublisher(_ password: Published<String>.Publisher) -> AnyPublisher<ValidatorMessage?, Never> {
        self
            .debounce(for: 0.4, scheduler: RunLoop.main)
            .removeDuplicates()
            .combineLatest(password)
            .map { confirmation, password -> ValidatorMessage? in
                guard password == confirmation else { return .confirmationPassword }
                
                return nil
            }
            .eraseToAnyPublisher()
    }
    
    var nameValidatorPublisher: AnyPublisher<ValidatorMessage?, Never> {
        self
            .debounce(for: 0.4, scheduler: RunLoop.main)
            .removeDuplicates()
            .map { name -> ValidatorMessage? in
                guard !name.isEmpty else { return .emptyName }
                
                return nil
            }
            .eraseToAnyPublisher()
    }
    
    var surnameValidatorPublisher: AnyPublisher<ValidatorMessage?, Never> {
        self
            .debounce(for: 0.4, scheduler: RunLoop.main)
            .removeDuplicates()
            .map { surname -> ValidatorMessage? in
                guard !surname.isEmpty else { return .emptySurName }
                
                return nil
            }
            .eraseToAnyPublisher()
    }
    
    var textValidatorPublisher: AnyPublisher<ValidatorMessage?, Never> {
        self
            .debounce(for: 0.4, scheduler: RunLoop.main)
            .removeDuplicates()
            .map { topic -> ValidatorMessage? in
                guard !topic.isEmpty else { return .emptyText }
                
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
        case incorrectDeliveryDate = "The delivery date should be in the future"
        case incorrectDeliveryAddress = "The delivery address should not be empty"
        case emptyText = "The text should not be empty"
    }
}
