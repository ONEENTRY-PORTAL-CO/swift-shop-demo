//
//  Product.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import Foundation
import OneEntry

struct Product: ProductType, Sendable {
    var id: Int
    var title: String
    var description: String
    var status: ProductStatus
    var price: Double
    var rate: Double
    var image: URL?
    var sticker: Sticker?
    var color: ProductColor?
}

extension Product {
    init?(from product: OneEntryProduct) {
        /*
         MARK: Just a heads up, the delivery might end up in our app’s product listing.

         Either way, each product opens in this init function for easier viewing in View mode.
         So, this is the perfect spot to search for delivery product and remove it from the catalog.
         */
        guard product.sku != "sh.dv" else { return nil }
        
        let image = product.attributeValues?.en_US.image?
            .imageValues?.first?
            .downloadLink
        
        let title = product.localizeInfos?.en_US?
            .title
        
        let price = product.attributeValues?.en_US.price?
            .doubleValue
        
        let description = product.attributeValues?.en_US.description?
            .textValues?
            .first?
            .plainValue
        
        let color = product.attributeValues?.en_US.color?
            .listValues
        
        let rate = product.attributeValues?.en_US.rate?
            .doubleValue
        
        guard let title, let price, let image else { return nil }
        
        let sticker = product.attributeValues?.en_US.sticker?.listValues
        
        self.id = product.id
        self.title = title
        self.description = description ?? ""
        self.price = price
        self.rate = rate ?? 0
        self.image = .init(string: image)
        self.status = .init(from: product)
        
        if let color {
            self.color = .init(from: color)
        }
        
        if let sticker {
            self.sticker = .init(from: sticker)
        }
    }
}

extension Product {
    static let cat = Product(
        id: 17,
        title: "Green Cat",
        description: "The developers' and CMS users' vast, unique experience became the basis of HeadlessCMS OneEntry. We know what the users want, so we took into account the needs of business owners, users and developers to create our product. All the tools we've developed are aimed to improve the processes of project management.",
        status: .available,
        price: 10.0,
        rate: .random(in: 2...5),
        image: URL(string: "https://sdk-sample.oneentry.cloud/cloud-static/files/project/page/17/image/cat.green.png"),
        sticker: .bestSeller,
        color: .blue
    )
    
    static let ninja = Product(
        id: 20,
        title: "Black Ninja",
        description: "The developers' and CMS users' vast, unique experience became the basis of HeadlessCMS OneEntry. We know what the users want, so we took into account the needs of business owners, users and developers to create our product. All the tools we've developed are aimed to improve the processes of project management.",
        status: .unavailable,
        price: 20.0,
        rate: .random(in: 2...5),
        image: URL(string: "https://sdk-sample.oneentry.cloud/cloud-static/files/project/page/13/image/ninja.black.png"),
        sticker: .bestSeller,
        color: .purple
    )        
}
