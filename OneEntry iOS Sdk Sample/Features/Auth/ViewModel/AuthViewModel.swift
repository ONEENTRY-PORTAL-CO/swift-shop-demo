//
//  AuthViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 28.07.2024.
//

import Foundation
import Combine
import OneEntry
import SwiftyBeaver
import FetchingResult
import SwiftUI

@MainActor
final class AuthViewModel: ObservableObject {
    @Published private(set) var user: FetchingResult<User> = .loading
    
    private var cancellable: Set<AnyCancellable> = []
    
    init() {
        // Слушаем события авторизации, чтобы обновить данные и дать пользователю доступ в приложение
        NotificationCenter.default
            .publisher(for: EmailAuthViewModel.didFinishAuthorization)
            .compactMap { $0.object as? User }
            .sink { user in
                withAnimation {
                    self.user = .success(user)
                }
            }
            .store(in: &cancellable)
    }
    
    /// Получаем пользователя
    /// Необходимо для первой инициализации данных, поскольку SDK поддерживает авто аудентификацию
    func fetchUser() async {
        self.user = .loading
        
        do {
            let user = try await AuthService.shared.user
                                    
            self.user = try .success(.init(from: user))
        } catch {
            SwiftyBeaver.error(error)
            
            self.user = .failure(error)
        }
    }
}
