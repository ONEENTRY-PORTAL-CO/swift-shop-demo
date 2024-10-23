//
//  Product.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import Foundation
import OneEntry

struct AnyProduct: ProductType, Sendable {
    var id: Int
    var title: String
    var description: String
    var status: ProductStatus
    var price: Double
    var currency: String
    var sale: Double?
    var rate: Double
    var image: URL?
    var sticker: Sticker?
    var color: ProductColor?
}

extension AnyProduct {
    static func == (lhs: AnyProduct, rhs: AnyProduct) -> Bool {
        lhs.id == rhs.id
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

extension AnyProduct {
    init?(from product: OneEntryProduct) {
        /*
         MARK: Just a heads up, the delivery might end up in our app’s product listing.

         Either way, each product opens in this init function for easier viewing in View mode.
         So, this is the perfect spot to search for delivery product and remove it from the catalog.
         */
        guard product.sku != "sh.dv" else { return nil }
        
        let langCode = Locale.selected.identifier
        
        let image = product
            .attributeValues?[langCode]
            .pic?
            .imageValues?.first?
            .downloadLink
        
        let title = product
            .localizeInfos?[langCode]?
            .title
        
        let price = product
            .attributeValues?[langCode]
            .price?
            .doubleValue
        
        let description = product
            .attributeValues?[langCode]
            .description?
            .textValues?
            .first?
            .plainValue
        
        let color = product
            .attributeValues?[langCode]
            .color?
            .listValues?
            .first
        
        let rate = product
            .attributeValues?[langCode]
            .rate?
            .doubleValue
        
        let sale = product
            .attributeValues?[langCode]
            .sale?
            .doubleValue
        
        let currency = product
            .attributeValues?[langCode]
            .currency?
            .stringValue
        
        guard let title, let price, let image, let currency else { return nil }
        
        let sticker = product
            .attributeValues?[langCode]
            .stickers?
            .listValues?
            .first
        
        self.id = product.id
        self.title = title
        self.description = description ?? ""
        self.price = price
        self.sale = sale
        self.rate = rate ?? 5
        self.image = image
        self.status = .init(from: product)
        self.currency = currency
        
        if let color {
            self.color = .init(from: color)
        }
        
        if let sticker {
            self.sticker = .init(from: sticker)
        }
    }
    
    init(_ product: any ProductType) {
        self.id = product.id
        self.title = product.title
        self.description = product.description
        self.status = product.status
        self.price = product.price
        self.rate = product.rate
        self.image = product.image
        self.sticker = product.sticker
        self.color = product.color
        self.currency = product.currency
    }
}

extension AnyProduct {
    static let cat = AnyProduct(
        id: 17,
        title: "Green Cat",
        description: "The developers' and CMS users' vast, unique experience became the basis of HeadlessCMS OneEntry. We know what the users want, so we took into account the needs of business owners, users and developers to create our product. All the tools we've developed are aimed to improve the processes of project management.",
        status: .available,
        price: 10.0,
        currency: "USD",
        rate: .random(in: 2...5),
        image: URL(string: "https://sdk-sample.oneentry.cloud/cloud-static/files/project/page/17/image/cat.green.png"),
        sticker: .bestSeller,
        color: .blue
    )
    
    static let ninja = AnyProduct(
        id: 20,
        title: "Black Ninja",
        description: "The developers' and CMS users' vast, unique experience became the basis of HeadlessCMS OneEntry. We know what the users want, so we took into account the needs of business owners, users and developers to create our product. All the tools we've developed are aimed to improve the processes of project management.",
        status: .unavailable,
        price: 20.0,
        currency: "USD",
        rate: .random(in: 2...5),
        image: URL(string: "https://sdk-sample.oneentry.cloud/cloud-static/files/project/page/13/image/ninja.black.png"),
        sticker: .bestSeller,
        color: .purple
    )        
}
