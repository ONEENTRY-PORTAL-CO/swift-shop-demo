//
//  Product.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import Foundation
import OneEntry

struct Product: ProductType {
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
    init?(from product: OneEntryProduct, status: ProductStatus = .available) {
        let image = product
            .localizeAttribute("image", languageCode: "en_US")?
            .imageValues?.first?
            .downloadLink
        
        let title = product
            .localizeInfo(languageCode: "en_US")?
            .title
        
        let price = product
            .localizeAttribute("price", languageCode: "en_US")?
            .doubleValue
        
        let description = product
            .localizeAttribute("description", languageCode: "en_US")?
            .textValues?
            .first?
            .plainValue
        
        let color = product
            .localizeAttribute("color", languageCode: "en_US")?
            .listValues
        
        let rate = product
            .localizeAttribute("rate", languageCode: "en_US")?
            .doubleValue
        
        guard let title, let price, let image else { return nil }
        
        let sticker = product.localizeAttribute("sticker", languageCode: "en_US")?.listValues
        
        self.id = product.id
        self.title = title
        self.description = description ?? ""
        self.price = price
        self.rate = rate ?? 0
        self.image = .init(string: image)
        self.status = status
        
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
