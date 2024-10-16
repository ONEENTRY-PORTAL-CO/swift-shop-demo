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
    var email: String
    var phone: String
    var address: String?
    var state: State
}

extension User {
    struct State: Codable, Sendable, Hashable {
        var favorites: [Int]? = nil
        var cart: [Cart]? = nil
    }
}

extension User.State {
    struct Cart: Codable, Sendable, Hashable {
        var id: Int
        var quantity: Int
    }
}

extension User.State {
    /// Необходимо перегрузить, чтобы обновления избранного не приводило к очистке корзины и наоборот
    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        if let favorites {
            try container.encode(favorites, forKey: .favorites)
        }
        
        if let cart {
            try container.encode(cart, forKey: .cart)
        }
    }
}

extension User {
    enum UserError: String, LocalizedError, Sendable {
        case decrypted = "The user's information could not be decrypted"
    }
    
    /// Преобразуем "некрасивые" данные OneEntry в более удобные формат
    /// - Parameter user: Модель данных OneEntry
    init(from user: OneEntry.User<State>) throws {
        let name = user
            .formData.first?
            .value
            .name_reg?
            .stringValue
        
        let email = user
            .formData.first?
            .value
            .email_notifications?
            .stringValue
        
        let phone = user
            .formData.first?
            .value
            .phone_reg?
            .stringValue
        
        let address = user
            .formData.first?
            .value
            .address_reg?
            .stringValue
        
        guard let name, let email, let phone else { throw UserError.decrypted }
        
        self.id = user.id
        self.name = name
        self.email = email
        self.phone = phone
        self.address = address
        self.state = user.state
    }
}

extension User {
    static let preview = User(
        id: -1,
        name: "Archibbald",
        email: "danilov.archibbald@gmail.com",
        phone: "79111234567",
        state: .init()
    )
}
