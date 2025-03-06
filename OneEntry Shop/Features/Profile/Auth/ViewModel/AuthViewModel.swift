//
//  AuthViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 28.07.2024.
//

import Foundation
import Combine
import FetchingResult
import SwiftUI
import os.log

@preconcurrency import OneEntryShared
import OneEntryAuth

@MainActor
final class AuthViewModel: ObservableObject {
    @Published private(set) var user: AuthState = .loading
    
    private var cancellable: Set<AnyCancellable> = []
    private let logger = Logger(subsystem: "OneEntry Shop", category: "auth")
    
    init() {
        // Слушаем события авторизации, чтобы обновить данные и дать пользователю доступ в приложение
        let center = NotificationCenter.default
        let authorizationEvent = center.publisher(for: EmailAuthViewModel.didFinishAuthorization)
        let logoutEvent = center.publisher(for: UserViewModel.didLogoutNotification)
        
        Publishers.Merge(authorizationEvent, logoutEvent)
            .map { notification -> AuthState in
                let object = notification.object
                
                guard let object, let user = object as? User else { return .unauthenticated }
                
                return .authenticated(user)
            }
            .sink { [weak self] user in                                
                withAnimation {
                    self?.user = user
                }
            }
            .store(in: &cancellable)
    }
    
    /// Получаем пользователя
    /// Необходимо для первой инициализации данных, поскольку SDK поддерживает авто аудентификацию
    func fetchUser() async {
        self.user = .loading
        
        do {
            let langCode = Locale.selected.identifier
            let user = try await UserService.shared.me(langCode: langCode)
                                    
            self.user = try .authenticated(.init(from: user))
        } catch {
            logger.debug("\(error.localizedDescription)")
            
            self.user = .unauthenticated
        }
    }
}
