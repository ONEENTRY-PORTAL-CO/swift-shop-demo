//
//  Category.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import Foundation
import OneEntry

struct Category: Identifiable, Equatable {
    var id: Int
    var title: String
    var products: [Product]
}

extension Category {
    init?(from page: OneEntryPage, products: [Product]) {
        guard let title = page.localizeInfo(languageCode: "en_US")?.title else { return nil }
        
        self.id = page.id
        self.title = title
        self.products = products
    }
}

extension Category {
    static let set = Category(id: 0, title: "Set", products: .init(repeating: .cat, count: 5))
    static let ships = Category(id: 1, title: "Ship designer", products: .init(repeating: .cat, count: 5))
    static let toys = Category(id: 2, title: "Soft Toy", products: .init(repeating: .cat, count: 5))
    static let planets = Category(id: 3, title: "Planets", products: .init(repeating: .cat, count: 5))
}
