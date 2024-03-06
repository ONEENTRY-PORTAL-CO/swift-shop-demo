//
//  CatalogResult.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import Foundation

struct CatalogResult {
    var products: [Product]
    var categories: [Category]
}

extension CatalogResult {
    static let preview = CatalogResult(
        products: .init(repeating: .cat, count: 20),
        categories: [
            .set,
            .planets,
            .ships,
            .toys
        ]
    )
}
