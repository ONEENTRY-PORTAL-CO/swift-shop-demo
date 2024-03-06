//
//  Product.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import Foundation
import OneEntry

struct Product: Identifiable, Equatable {
    var id: Int
    var title: String
    var price: Double
    var image: URL?
    var sticker: Sticker?
}

extension Product {
    init?(from product: OneEntryProduct) {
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
        
        guard let title, let price, let image else { return nil }
        
        let sticker = product.localizeAttribute("sticker", languageCode: "en_US")?.listValues
        
        self.id = product.id
        self.title = title
        self.price = price
        self.image = .init(string: image)
        
        if let sticker {
            self.sticker = .init(from: sticker)
        }
    }
}

extension Product {
    static let cat = Product(
        id: 0,
        title: "All Ships",
        price: 10.0,
        image: URL(string: "https://sdk-sample.oneentry.cloud/cloud-static/files/project/page/30/image/товар-19.png"),
        sticker: .bestSeller
    )
}
