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
    var currency: String
    var description: String
    var rate: Double
    var image: URL?
    var sticker: Sticker?
    var colors: [ProductColor]
    var status: ProductStatus
    var images: ImagesContainer
    var sale: Double?
    
    struct ImagesContainer: Hashable, Sendable {
        var first: URL?
        var second: URL?
    }
}

extension ProductSet: ProductType {
    init?(from product: OneEntryProduct) {
        let langCode = Locale.selected.identifier
        let parent = AnyProduct(from: product)
        
        let images = product.attributeValues?[langCode]
            .more_pic?
            .imageValues
        
        let sale = product.attributeValues?[langCode]
            .sale?
            .doubleValue
        
        guard let parent, let images, let sale, images.count >= 2 else { return nil }
        
        self = .init(
            id: parent.id,
            title: parent.title,
            price: parent.price,
            currency: parent.currency,
            description: parent.description,
            rate: parent.rate,
            image: parent.image,
            sticker: parent.sticker,
            colors: parent.colors,
            status: parent.status,
            images: .init(
                first: images[0].downloadLink,
                second: images[1].downloadLink
            ),
            sale: sale
        )
    }
}
