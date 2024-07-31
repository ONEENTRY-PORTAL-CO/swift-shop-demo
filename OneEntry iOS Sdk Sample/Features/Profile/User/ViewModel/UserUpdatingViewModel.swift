//
//  UserUpdatingViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 29.07.2024.
//

import Foundation
import Combine
import SwiftUI
import SwiftyBeaver
import HMToasts
import OneEntry

@MainActor
class UserUpdatingViewModel: PhoneViewModel {
    @Published var name = ""
    @Published var surname = ""
    @Published var email = ""
    @Published var loading = false
    
    @Published private(set) var user: User
    @Published private(set) var shouldSave = false
    
    @Published private(set) var nameChanged = false
    @Published private(set) var surnameChanged = false
    @Published private(set) var emailChanged = false
    @Published private(set) var phoneChanged = false
    
    @Published private(set) var nameFailureMessage: String? = nil
    @Published private(set) var surnameFailureMessage: String? = nil
    @Published private(set) var emailFailureMessage: String? = nil
    @Published private(set) var phoneFailureMessage: String? = nil
    
    private var cancellable: Set<AnyCancellable> = []
    
    init(_ user: User) {
        self.user = user
        
        super.init()
        
        self.name = user.name
        self.surname = user.surname
        self.email = user.email
        self.unformattedPhone = user.phone
        
        Publishers.CombineLatest4(
            $nameChanged,
            $surnameChanged,
            $emailChanged,
            $phoneChanged
        )
        .map { $0 || $1 || $2 || $3 }
        .assign(to: \.shouldSave, on: self)
        .store(in: &cancellable)
        
        Publishers.CombineLatest(
            $name,
            $name.nameValidatorPublisher
        )
        .sink { [weak self] value, message in
            withAnimation {
                self?.nameChanged = value != self?.user.name
                self?.nameFailureMessage = message?.rawValue
            }
        }
        .store(in: &cancellable)
        
        Publishers.CombineLatest(
            $surname,
            $surname.surnameValidatorPublisher
        )
        .sink { [weak self] value, message in
            withAnimation {
                self?.surnameChanged = value != self?.user.surname
                self?.surnameFailureMessage = message?.rawValue
            }
        }
        .store(in: &cancellable)
        
        Publishers.CombineLatest(
            $email,
            $email.emailValidatorPublisher
        )
        .sink { [weak self] value, message in
            withAnimation {
                self?.emailChanged = value != self?.user.email
                self?.emailFailureMessage = message?.rawValue
            }
        }
        .store(in: &cancellable)
        
        Publishers.CombineLatest(
            $phone,
            $phone.phoneValidatorPublisher
        )
        .sink { [weak self] value, message in
            withAnimation {
                self?.phoneChanged = self?.unformattedPhone != self?.user.phone
                self?.phoneFailureMessage = message?.rawValue
            }
        }
        .store(in: &cancellable)
    }
    
    func save() async {
        loading = true
        
        do {
            guard let phone else { throw UpdatingError.invalidPhone }
            
            try await AuthService.shared.changeUser(form: "user", langCode: "en_US") {
                AuthDataContainer {
                    AuthData(marker: "login", value: email)
                }
                
                FormDataContainer {
                    FormData(marker: "email", value: email)
                    FormData(marker: "phone", value: "\(phone)")
                    FormData(marker: "name", value: name)
                    FormData(marker: "surname", value: surname)
                }
            }
        } catch {
            SwiftyBeaver.error(error)
            
            Toast.shared.present(
                title: error.localizedDescription,
                symbol: "person.fill.xmark.rtl",
                tint: .red
            )
        }
        
        loading = false
    }
}

extension UserUpdatingViewModel {
    enum UpdatingError: String, LocalizedError, Sendable {
        case invalidPhone = "The phone number could not be processed. It may be specified in the wrong format"
        
        var errorDescription: String? { rawValue }
    }
}
