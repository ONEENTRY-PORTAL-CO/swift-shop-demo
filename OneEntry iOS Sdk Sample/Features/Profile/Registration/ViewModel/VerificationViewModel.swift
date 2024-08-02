//
//  VerificationViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 26.07.2024.
//

import Foundation
import SwiftyBeaver
import Combine
import HMToasts
import OneEntry
import SwiftUI

@MainActor
final class VerificationViewModel: ObservableObject {
    let identifier: String
    let codeLifetime: Int
    let codeLength: Int
    
    @Published var code = ""
    
    @Published private(set) var border = AnyShapeStyle(.clear)
    @Published private(set) var loading = false
    @Published private(set) var showTimer = true
    @Published private(set) var codeLifeInterval = Date.now...(Date.now + 5)
    
    @Published private var timer = 120
    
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
    
    func activate() async {
        loading = true
        
        do {
            // TODO: Удалить костыль в Xcode 16 Beta 4
            let code = code
            let email = identifier
            
            let success = try await AuthService.shared.activate(user: email, code: code, with: "email")
            
            if !success {
                throw VerificationError.activationFailed
            }
            
            withAnimation {
                border = .init(.green)
            }
            
            try await Task.sleep(for: .seconds(1))
            
            NotificationCenter.default.post(
                name: VerificationViewModel.didFinishActivation,
                object: nil
            )
            
            Toast.shared.present(
                title: "Success",
                symbol: "checkmark",
                tint: .green
            )
            
        } catch {
            SwiftyBeaver.error(error)
            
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

extension VerificationViewModel {
    enum VerificationError: String, LocalizedError, Sendable {
        case activationFailed = "Activation failed"
        
        var errorDescription: String? { rawValue }
    }
    
    static let didFinishActivation = Notification.Name("didFinishActivation")
}
