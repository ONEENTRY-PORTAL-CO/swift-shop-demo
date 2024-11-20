//
//  AuthState.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 29.07.2024.
//

import Foundation

enum AuthState {
    case authenticated(_ user: User)
    case unauthenticated
    case loading
}

extension AuthState {
    var isAuthorized: Bool {
        switch self {
            case .authenticated: return true
            default: return false
        }
    }
}
