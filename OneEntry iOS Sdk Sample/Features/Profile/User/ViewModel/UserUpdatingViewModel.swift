//
//  UserUpdatingViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 29.07.2024.
//

import Foundation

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
    
    init(_ user: User) {
        self.user = user
        
        super.init()
                
        self.name = user.name
        self.surname = user.surname
        self.email = user.email
        self.unformattedPhone = user.phone
    }
}
