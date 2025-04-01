//
//  UserUpdatingViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 29.07.2024.
//

import Foundation
import Combine
import SwiftUI
import os.log
import HMToasts
import FirebaseMessaging

@preconcurrency import OneEntryShared
import OneEntryAuth
import OneEntryForm

@MainActor
class UserUpdatingViewModel: PhoneViewModel {
    @Published var name = ""
    @Published var email = ""
    @Published var address = ""
    @Published var loading = false
    
    @Published private(set) var user: User
    @Published private(set) var shouldSave = false
    
    @Published private(set) var nameChanged = false
    @Published private(set) var surnameChanged = false
    @Published private(set) var emailChanged = false
    @Published private(set) var phoneChanged = false
    @Published private(set) var addressChanged = false
    
    @Published private(set) var nameFailureMessage: String? = nil
    @Published private(set) var surnameFailureMessage: String? = nil
    @Published private(set) var emailFailureMessage: String? = nil
    @Published private(set) var phoneFailureMessage: String? = nil
    
    var cancellable: Set<AnyCancellable> = []
    let logger = Logger(subsystem: "OneEntry Shop", category: "user")
    
    init(_ user: User) {
        self.user = user
        
        super.init()
        
        self.name = user.name
        self.email = user.email
        self.formattedPhone = user.phone
        self.address = user.address ?? ""
        
        Publishers.CombineLatest4(
            $nameChanged,
            $surnameChanged,
            $emailChanged,
            $phoneChanged
        )
        .map { $0 || $1 || $2 || $3 }
        .combineLatest($addressChanged)
        .map { $0 || $1 }
        .assign(to: &$shouldSave)
        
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
            $formattedPhone,
            $formattedPhone.phoneValidatorPublisher
        )
        .sink { [weak self] value, message in
            withAnimation {
                self?.phoneChanged = self?.unformattedPhone != self?.user.phone
                self?.phoneFailureMessage = message?.rawValue
            }
        }
        .store(in: &cancellable)
        
        $address
            .debounce(for: 0.2, scheduler: RunLoop.main)
            .sink { [weak self] address in
                self?.addressChanged = address != (self?.user.address ?? "")
            }
            .store(in: &cancellable)
    }
    
    func save() async {
        loading = true
        
        do {
            let langCode = Locale.selected.identifier
            let fcmToken = try? await Messaging.messaging().token()
            
            try await UserService.shared.update(formIdentifier: "reg", langCode: langCode) {
                AuthDataContainer {
                    if emailChanged {
                        AuthData(marker: "email_reg", value: email)
                    }
                }
                
                FormDataContainer {
                    Locale(langCode) {
                        FormData(marker: "name_reg", attribute: AttributeValue(string: name))
                        FormData(marker: "address_reg", attribute: AttributeValue(string: address))
                        
                        if !unformattedPhone.isEmpty && phoneChanged {
                            FormData(marker: "phone_reg", attribute: AttributeValue(string: unformattedPhone))
                        }
                        
                        if emailChanged {
                            FormData(marker: "email_notifications", attribute: AttributeValue(string: email))
                        }
                    }
                }
                
                NotificationData(
                    email: email,
                    phonePush: fcmToken.map { [$0] } ?? [],
                    phoneSMS: unformattedPhone
                )
            }
            
            reset()
        } catch {
            logger.error("\(error.localizedDescription)")
            
            Toast.shared.present(
                title: error.localizedDescription,
                symbol: "person.fill.xmark.rtl",
                tint: .red
            )
        }
        
        loading = false
    }
    
    func reset() {
        nameChanged = false
        surnameChanged = false
        emailChanged = false
        phoneChanged = false
        addressChanged = false
        
        user.name = name
        user.email = email
        user.address = address
        user.phone = unformattedPhone
    }
}

extension UserUpdatingViewModel {
    enum UpdatingError: String, LocalizedError, Sendable {
        case invalidPhone = "The phone number could not be processed. It may be specified in the wrong format"
        
        var errorDescription: String? { rawValue }
    }
}
