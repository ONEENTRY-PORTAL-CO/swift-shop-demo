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
    
    @Published var code = ""
    @Published var navigate = false
        
    @Published private(set) var loading = false
    @Published private(set) var showTimer = true
    @Published private(set) var codeLength = 6
    @Published private(set) var codeLifeInterval = Date.now...(Date.now + 5)
    
    @Published private var timer = 120
    @Published private var codeLifetime = 120
    
    private let timerPublisher = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    private var cancellable: Set<AnyCancellable> = []
    
    init() {
        super.init()
        
        timerPublisher
            .filter { _ in
                self.showTimer
            }
            .sink { _ in
                self.timer -= 1
            }
            .store(in: &cancellable)
        
        $timer
            .sink { time in
                if time <= 0 {
                    self.showTimer = false
                    self.timer = self.codeLifetime
                }
            }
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
                let start = Date.now
                let end = Date.now + TimeInterval(config.systemCodeTlsSec)
                
                codeLifetime = config.systemCodeTlsSec
                timer = config.systemCodeTlsSec
                codeLength = config.systemCodeLength
                codeLifeInterval = start...end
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
    
    func activate() async {
        loading = true
        
        do {
            // TODO: Удалить костыль в Xcode 16 Beta 4
            let code = code
            let email = email
            
            let success = try await AuthService.shared.activate(user: email, code: code, with: "email")
            
            if !success {
                throw RegistrationError.activationFailed
            }
            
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
    
    func resend() async {
        do {
            let start = Date.now
            let end = Date.now + TimeInterval(codeLifetime)
            
            showTimer = true
            timer = codeLifetime
            codeLifeInterval = start...end
            
            let email = email
            
            try await AuthService.shared.generateCode(email, event: "user-activation", with: "email")
            
            Toast.shared.present(
                title: "New code successfully sent",
                symbol: "bell.badge",
                tint: .green
            )
        } catch {
            SwiftyBeaver.error(error)
            
            Toast.shared.present(
                title: error.localizedDescription,
                symbol: "exclamationmark.shield",
                tint: .red
            )
        }
    }
}

extension RegistrationViewModel {
    enum RegistrationError: String, LocalizedError, Sendable {
        case phoneNumberNotFound = "Phone number not found"
        case activationFailed = "Activation failed"
        
        var errorDescription: String? { rawValue }
    }
}
