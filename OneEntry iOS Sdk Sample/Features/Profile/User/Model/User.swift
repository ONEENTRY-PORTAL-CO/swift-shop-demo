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
    init(from user: OneEntry.User) throws {
        let name = user.formData.en_US.name?.stringValue
        let surname = user.formData.en_US.surname?.stringValue
        let email = user.formData.en_US.email?.stringValue
        let phone = user.formData.en_US.phone?.stringValue
        let address = user.formData.en_US.address?.stringValue
        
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
