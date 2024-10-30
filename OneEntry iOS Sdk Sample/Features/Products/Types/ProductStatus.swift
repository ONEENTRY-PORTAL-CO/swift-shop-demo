//
//  ProductStatus.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 15.05.2024.
//

import Foundation
import OneEntry

struct ProductStatus: Identifiable, Hashable, Sendable {
    var id: String
    var title: String
    var localizationIdentifier: String {
        if self == .available {
            "add_to_cart_button"
        } else {
            "out_of_stock_button"
        }
    }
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
    static let available = ProductStatus(id: "in_stock", title: "In stock")
    static let unavailable = ProductStatus(id: "out_of_stock", title: "Out of stock")
}
