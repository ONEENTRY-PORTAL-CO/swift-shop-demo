//
//  User.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 28.07.2024.
//

import Foundation

import OneEntryShared
import OneEntryAuth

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
    init(from user: OneEntryShared.User) throws {
        let name = try user
            .formData.first?
            .value
            .first { $0.marker == "name_reg" }?
            .valueAsString()
        
        let phone = try user
            .formData.first?
            .value
            .first { $0.marker == "phone_reg" }?
            .valueAsString() ?? ""
        
        let address = try user
            .formData.first?
            .value
            .first { $0.marker == "address_reg" }?
            .valueAsString()
        
        guard let name else { throw UserError.decrypted }
        
        self.id = Int(user.id)
        self.name = name
        self.email = user.identifier
        self.phone = phone == "+00000000000" ? "" : phone
        self.address = address
        self.state = try user.state()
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
