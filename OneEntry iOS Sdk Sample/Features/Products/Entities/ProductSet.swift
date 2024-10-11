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
    var parent: AnyProduct
    var products: [AnyProduct]
}

extension ProductSet: ProductType {
    var description: String {
        get { parent.description }
        set { parent.description = newValue }
    }
    
    var rate: Double {
        get { parent.rate }
        set { parent.rate = newValue }
    }
    
    var image: URL? {
        get { parent.image }
        set { parent.image = newValue }
    }
    
    var sticker: Sticker? {
        get { parent.sticker }
        set { parent.sticker = newValue }
    }
    
    var color: ProductColor? {
        get { parent.color }
        set { parent.color = newValue }
    }
    
    var status: ProductStatus {
        get { parent.status }
        set { parent.status = newValue }
    }
    
    var oldPrice: Double {
        products
            .map(\.price)
            .reduce(0, +)
    }
    
    init?(from product: OneEntryProduct, products: [AnyProduct]) {
        let langCode = Locale.selected.identifier
        
        let title = product
            .localizeInfos?[langCode]?
            .title
        
        let price = product
            .attributeValues?[langCode]
            .price?
            .doubleValue
        
        let parent = AnyProduct(from: product)
        
        guard let title, let price, let parent else { return nil }
                        
        self.id = product.id
        self.title = title
        self.price = price
        self.products = products
        self.parent = parent
    }
    
    static let preview = ProductSet(
        id: 15,
        title: "Black Cat / Black Cat",
        price: 10,
        parent: .cat,
        products: [
            .cat,
            .ninja
        ]
    )
}
