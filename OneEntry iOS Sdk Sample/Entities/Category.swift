//
//  Category.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import Foundation
import OneEntry

struct Category: Identifiable {
    var id: String = UUID().uuidString
    var title: String
    var url: String
}

extension Category: Equatable, Hashable {
    static func ==(lhs: Category, rhs: Category) -> Bool {
        lhs.url == rhs.url
    }
}

extension Category {
    init?(from page: OneEntryPage) {
        guard let title = page.localizeInfo(languageCode: "en_US")?.title else { return nil }
        
        self.id = page.pageUrl
        self.url = page.pageUrl
        self.title = title
    }
    
    init?(from block: OneEntryBlock) {
        let title = block.localizeInfo(languageCode: "en_US")?.title
        let url = block.localizeAttribute("page", languageCode: "en_US")?.stringValue
        
        guard let title, let url else { return nil }
        
        self.id = url
        self.url = url
        self.title = title
    }
}

extension Category {
    static let all = Category(
        title: "All",
        url: "all"
    )
    
    static let set = Category(
        title: "Set",
        url: "set"
    )
    
    static let ships = Category(
        title: "Ship designer",
        url: "ship_designer"
    )
    
    static let toys = Category(
        title: "Soft Toy",
        url: "soft_toy"
    )
    
    static let planets = Category(
        title: "Planets",
        url: "planets"
    )
}

extension [Category] {
    static let preview: [Category] = [
        .all,
        .set,
        .planets,
        .ships,
        .toys
    ]
}
