//
//  ProductStatus.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 15.05.2024.
//

import Foundation
import OneEntry

struct ProductStatus: Identifiable, Codable, Hashable, Sendable {
    var id: String
    var title: String
}

// MARK: - Inits
extension ProductStatus {
    init(from product: OneEntryProduct) {
        let langCode = Locale.selected.identifier
        let identifier = product.statusIdentifier
        let title = product.statusLocalizeInfos?[langCode]?.title
        
        guard let identifier, let title else { self = .unavailable; return }
        
        self.init(id: identifier, title: title)
    }
}

// MARK: Previews
extension ProductStatus {
    static let available = ProductStatus(id: "available", title: "ADD TO CART")
    static let unavailable = ProductStatus(id: "unavailable", title: "PRE-ORDER")        
}
