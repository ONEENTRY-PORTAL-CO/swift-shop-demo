//
//  UserViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 28.07.2024.
//

import Foundation
import Combine
import OneEntry

@MainActor
final class AuthViewModel: ObservableObject {
    @Published private(set) var user: User?
    
    private var cancellable: Set<AnyCancellable> = []
    
    init() {
        // Слушаем события авторизации, чтобы обновить данные и дать пользователю доступ в приложение
        NotificationCenter.default
            .publisher(for: EmailAuthViewModel.didFinishAuthorization)
            .compactMap { $0.object as? User }
            .assign(to: \.user, on: self)
            .store(in: &cancellable)
    }
    
    
    /// Получаем пользователя
    /// Необходимо для первой инициализации данных, поскольку SDK поддерживает авто аудентификацию
    func fetchUser() async {
        guard let user = try? await AuthService.shared.user else { return }
        
        self.user = .init(from: user)
    }
}
