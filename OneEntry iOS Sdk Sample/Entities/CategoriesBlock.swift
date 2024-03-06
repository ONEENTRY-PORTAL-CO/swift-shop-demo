//
//  CategoriesBlock.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 05.03.2024.
//

import Foundation
import OneEntry

struct CategoriesBlock: Identifiable, Equatable {
    var id: Int
    var title: String
    var pageURL: String
}

extension CategoriesBlock {
    init?(from block: OneEntryBlock) {
        guard let title = block.localizeInfo(languageCode: "en_US")?.title,
              let page = block.localizeAttribute("page", languageCode: "en_US")?.stringValue
        else { return nil }
        
        self.id = block.id
        self.title = title
        self.pageURL = page
    }
}

extension CategoriesBlock {
    static let shipDesigner = CategoriesBlock(id: 0, title: "Ship designer", pageURL: "catalog_ship_designer")
    static let softToy = CategoriesBlock(id: 1, title: "Soft Toy", pageURL: "catalog_soft_toy")
    static let set = CategoriesBlock(id: 2, title: "Set", pageURL: "catalog_set")
    static let planets = CategoriesBlock(id: 3, title: "Ship designer", pageURL: "catalog_planets")
}
