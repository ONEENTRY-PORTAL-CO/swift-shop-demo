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
import Combine

@MainActor
final class EmailAuthViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    
    @Published private(set) var loading = false
    @Published private(set) var isValid = false
    
    @Published private(set) var emailMessage: String?
    @Published private(set) var passwordMessage: String?
    
    private var cancellable = Set<AnyCancellable>()
    
    init() {
        emailValidatorPublisher
            .dropFirst()
            .map(\.?.rawValue)
            .assign(to: \.emailMessage, on: self)
            .store(in: &cancellable)
        
        passwordValidatorPublisher
            .dropFirst()
            .map(\.?.rawValue)
            .assign(to: \.passwordMessage, on: self)
            .store(in: &cancellable)
        
        Publishers.CombineLatest($emailMessage, $passwordMessage)
            .dropFirst()
            .map { $0 == nil && $1 == nil }
            .assign(to: \.isValid, on: self)
            .store(in: &cancellable)
    }
    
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

private extension EmailAuthViewModel {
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
                guard !$0.isEmpty else { return ValidatorMessage.emptyPassword }
                
                return nil
            }
            .eraseToAnyPublisher()
    }
}

extension EmailAuthViewModel {
    static let didFinishAuthorization = Notification.Name("didFinishAuthorization")
    
    enum ValidatorMessage: String {
        case emailFormat = "Incorrect email format"
        case emptyPassword = "The password cannot be empty "
    }
}
