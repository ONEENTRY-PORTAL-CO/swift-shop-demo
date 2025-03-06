//
//  VerificationViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 26.07.2024.
//

import Foundation
import os.log
import Combine
import HMToasts
import SwiftUI

@preconcurrency import OneEntryShared
import OneEntryAuth
import OneEntryForm

@MainActor
final class VerificationViewModel: ObservableObject, LocalizationObject {
    let identifier: String
    let codeLifetime: Int
    let codeLength: Int
    
    @Published var code = ""
    @Published var localizations: [String : String] = [:]
    
    @Published private(set) var border = AnyShapeStyle(.clear)
    @Published private(set) var loading = false
    @Published private(set) var showTimer = true
    @Published private(set) var codeLifeInterval = Date.now...(Date.now + 5)
    
    @Published private var timer = 120
    
    private let logger = Logger(subsystem: "OneEntry Shop", category: "verification")
    private let timerPublisher = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    private var cancellable: Set<AnyCancellable> = []
    
    init(identifier: String, lifetime: Int = 120, length: Int = 6) {
        let start = Date.now
        let end = Date.now + TimeInterval(lifetime)
        
        self.identifier = identifier
        self.codeLength = length
        self.codeLifetime = lifetime
        self.timer = lifetime
        self.codeLifeInterval = start...end
        
        timerPublisher
            .filter { _ in
                self.showTimer
            }
            .sink { [weak self] _ in
                self?.timer -= 1
            }
            .store(in: &cancellable)
        
        $timer
            .sink { [weak self] time in
                if time <= 0 {
                    self?.showTimer = false
                    self?.timer = lifetime
                }
            }
            .store(in: &cancellable)
    }
    
    func activate(email: String, password: String) async {
        loading = true
        
        do {
            let langCode = Locale.selected.identifier
            
            try await AuthProviderService.shared.activate(
                marker: "email",
                userIdentifier: identifier,
                code: code
            )
                                    
            withAnimation {
                border = .init(.green)
            }
            
            try await AuthProviderService.shared.auth(marker: "email") {
                AuthData(marker: "email_reg", value: email)
                AuthData(marker: "password_reg", value: password)
            }
            
            let user = try await UserService.shared.me(langCode: langCode)
            let decrypted = try User(from: user)
            
            NotificationCenter.default.post(
                name: EmailAuthViewModel.didFinishAuthorization,
                object: decrypted
            )
            
        } catch {
            logger.error("\(error.localizedDescription)")
            
            Toast.shared.present(
                title: error.localizedDescription,
                symbol: "exclamationmark.shield",
                tint: .red
            )
            
            withAnimation {
                border = .init(.red)
            }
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
            
            let email = identifier
            
            try await AuthProviderService.shared.generateCode(marker: email, userIdentifier: "reg", eventIdentifier: "email")
            
            Toast.shared.present(
                title: "New code successfully sent",
                symbol: "bell.badge",
                tint: .green
            )
        } catch {
            logger.error("\(error.localizedDescription)")
            
            Toast.shared.present(
                title: error.localizedDescription,
                symbol: "exclamationmark.shield",
                tint: .red
            )
        }
    }
}

extension VerificationViewModel {
    enum VerificationError: String, LocalizedError, Sendable {
        case activationFailed = "Activation failed"
        
        var errorDescription: String? { rawValue }
    }
}
