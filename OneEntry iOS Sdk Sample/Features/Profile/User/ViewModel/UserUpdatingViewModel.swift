//
//  UserUpdatingViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 29.07.2024.
//

import Foundation
import Combine
import SwiftUI

@MainActor
class UserUpdatingViewModel: PhoneViewModel {
    @Published var name = ""
    @Published var surname = ""
    @Published var email = ""
    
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
        // TODO: Сохранение данных пользователя на сервере
    }
}
