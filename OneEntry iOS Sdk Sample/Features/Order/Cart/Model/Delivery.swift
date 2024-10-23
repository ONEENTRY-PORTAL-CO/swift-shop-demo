//
//  Delivery.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 8/2/24.
//

import Foundation
import OneEntry

struct Delivery: Identifiable, Hashable {
    var id: Int
    var title: String
    var image: URL?
    var price: Double
    var currency: String
}

extension Delivery {
    static let preview = Delivery(
        id: 100000,
        title: "Delivery",
        image: .init(string: "https://sdk-sample.oneentry.cloud/cloud-static/files/project/page/55/image/delivery.svg"),
        price: 2.0,
        currency: "USD"
    )
    
    var asProduct: AnyProduct {
        .init(
            id: id,
            title: title,
            description: "Delivery",
            status: .available,
            price: price,
            currency: currency,
            rate: 5,
            colors: []
        )
    }
    
    init?(from product: OneEntryProduct) {
        let langCode = Locale.selected.identifier
        
        let title = product
            .localizeInfos?[langCode]?
            .title
        
        let image = product
            .attributeValues?[langCode]
            .pic?
            .imageValues?
            .first?
            .downloadLink
        
        let currency = product
            .attributeValues?[langCode]
            .service_currency?
            .stringValue
        
        let price = product.price
        
        guard let title, let image, let price, let currency else { return nil }
        
        self.id = product.id
        self.title = title
        self.image = image
        self.price = price
        self.currency = currency
    }
}
