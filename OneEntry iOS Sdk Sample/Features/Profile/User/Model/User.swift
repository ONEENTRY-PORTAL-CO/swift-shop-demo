//
//  User.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 28.07.2024.
//

import Foundation
import OneEntry

struct User: Identifiable, Hashable {
    var id: Int
    var name: String
    var surname: String
    var email: String
    var phone: String
    var address: String?
}

extension User {
    enum UserError: String, LocalizedError, Sendable {
        case decrypted = "The user's information could not be decrypted"
    }
    
    /// Преобразуем "некрасивые" данные OneEntry в более удобные формат
    /// - Parameter user: Модель данных OneEntry
    init(from user: OneEntry.EmptyStateUser) throws {
        let name = user
            .formData.first?
            .value
            .name?
            .stringValue
        
        let surname = user
            .formData.first?
            .value
            .surname?
            .stringValue
        
        let email = user
            .formData.first?
            .value
            .email?
            .stringValue
        
        let phone = user
            .formData.first?
            .value
            .phone?
            .stringValue
        
        let address = user
            .formData.first?
            .value
            .address?
            .stringValue
        
        guard let name, let surname, let email, let phone else { throw UserError.decrypted }
        
        self.id = user.id
        self.name = name
        self.surname = surname
        self.email = email
        self.phone = phone
        self.address = address
    }
}

extension User {
    static let preview = User(
        id: -1,
        name: "Archibbald",
        surname: "Danilov",
        email: "danilov.archibbald@gmail.com",
        phone: "79111234567"
    )
}
