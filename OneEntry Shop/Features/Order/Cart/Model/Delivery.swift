//
//  Delivery.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 8/2/24.
//

import Foundation

import OneEntryShared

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
    
    init?(from product: Product) {
        let langCode = Locale.selected.identifier
        
        let title = product
            .localizeInfos[langCode]?
            .title
        
        let image = try? product
            .attributeValues[langCode]?["pic"]?
            .valueAsImages()
            .first?
            .downloadLink
        
        let currency = try? product
            .attributeValues[langCode]?["service_currency"]?
            .valueAsString()
        
        let price = product.price
        
        guard let title, let image, let price, let currency else { return nil }
        
        self.id = Int(product.id)
        self.title = title
        self.image = URL(string: image)
        self.price = price.doubleValue
        self.currency = currency
    }
}
