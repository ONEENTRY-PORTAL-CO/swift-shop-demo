//
//  Category.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import Foundation
import OneEntry

struct Category: Identifiable {
    var id: Int
    var title: String
    var url: String?
    var products: [Product]
}

extension Category: Equatable {
    static func ==(lhs: Category, rhs: Category) -> Bool {
        lhs.title == rhs.title        
    }
}

extension Category {
    init?(from page: OneEntryPage, products: [Product]) {
        guard let title = page.localizeInfo(languageCode: "en_US")?.title else { return nil }
        
        self.id = page.id
        self.url = page.pageUrl
        self.title = title
        self.products = products
    }
    
    init?(from block: OneEntryBlock) {
        let title = block.localizeInfo(languageCode: "en_US")?.title
        let url = block.localizeAttribute("page", languageCode: "en_US")?.stringValue
        
        guard let title else { return nil }
        
        self.id = block.id
        self.url = url
        self.title = title
        self.products = block.products?.compactMap { Product(from: $0) } ?? []
    }
}

extension Category {
    static let set = Category(
        id: 0,
        title: "Set",
        url: "set",
        products: .init(
            repeating: .cat,
            count: 5
        )
    )
    static let ships = Category(
        id: 1,
        title: "Ship designer", 
        url: "ship_designer",
        products: .init(
            repeating: .cat,
            count: 5
        )
    )
    static let toys = Category(
        id: 2,
        title: "Soft Toy",
        url: "soft_toy",
        products: .init(
            repeating: .cat,
            count: 5
        )
    )
    static let planets = Category(
        id: 3,
        title: "Planets",
        url: "planets",
        products: .init(
            repeating: .cat,
            count: 5
        )
    )
}
