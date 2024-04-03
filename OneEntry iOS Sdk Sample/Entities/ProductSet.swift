//
//  ProductSet.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 03.04.2024.
//

import Foundation
import OneEntry

struct ProductSet: Identifiable {
    var id: Int
    var title: String
    var price: Double
    var products: [Product]
}

extension ProductSet {
    var oldPrice: Double {
        products
            .map(\.price)
            .reduce(0, +)
    }
    
    init?(from product: OneEntryProduct, products: [Product]) {
        let title = product.localizeInfo(languageCode: "en_US")?.title
        let price = product.localizeAttribute("price", languageCode: "en_US")?.doubleValue
        
        guard let title, let price else { return nil }
        
        self.id = product.id
        self.title = title
        self.price = price
        self.products = products
    }
    
    static let preview = ProductSet(id: 15, title: "Black Cat / Black Cat", price: 10, products: [
        .cat,
        .ninja
    ])
}
