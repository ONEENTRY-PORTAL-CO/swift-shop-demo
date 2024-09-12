//
//  Category.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import Foundation
import OneEntry

struct Category: Identifiable, Equatable, Hashable {
    var id: String = UUID().uuidString
    var title: String
    var url: String
}

extension Category {
    init?(from page: OneEntryPage) {
        let langCode = Locale.selected.identifier
        
        guard let title = page.localizeInfos?[langCode]?.title else { return nil }
        
        self.id = page.pageUrl
        self.url = page.pageUrl
        self.title = title
    }
}

extension Category {
    static let all = Category(
        title: .init(localized: "All"),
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
