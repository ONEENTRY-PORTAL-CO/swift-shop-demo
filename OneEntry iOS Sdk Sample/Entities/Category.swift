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
    var url: String
}

extension Category: Equatable {
    static func ==(lhs: Category, rhs: Category) -> Bool {
        lhs.url == rhs.url
    }
}

extension Category {
    init?(from page: OneEntryPage) {
        guard let title = page.localizeInfo(languageCode: "en_US")?.title else { return nil }
        
        self.id = page.id
        self.url = page.pageUrl
        self.title = title
    }
    
    init?(from block: OneEntryBlock) {
        let title = block.localizeInfo(languageCode: "en_US")?.title
        let url = block.localizeAttribute("page", languageCode: "en_US")?.stringValue
        
        guard let title, let url else { return nil }
        
        self.id = block.id
        self.url = url
        self.title = title
    }
}

extension Category {
    static let set = Category(
        id: 0,
        title: "Set",
        url: "set"
    )
    static let ships = Category(
        id: 1,
        title: "Ship designer", 
        url: "ship_designer"
    )
    static let toys = Category(
        id: 2,
        title: "Soft Toy",
        url: "soft_toy"
    )
    static let planets = Category(
        id: 3,
        title: "Planets",
        url: "planets"
    )
}
