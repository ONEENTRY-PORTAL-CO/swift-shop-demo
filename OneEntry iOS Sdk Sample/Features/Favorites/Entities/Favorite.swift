//
//  Favorite.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import Foundation
import SwiftData

@Model
final class Favorite {
    @Attribute(.unique) var id: Int
    
    var title: String
    var body: String
    var price: Double
    var rate: Double
    var status: ProductStatus
    var image: URL?
    var sticker: Sticker?
    
    init(from product: any ProductType) {
        self.id = product.id
        self.title = product.title
        self.body = product.description
        self.price = product.price
        self.rate = product.rate
        self.image = product.image
        self.sticker = product.sticker
        self.status = product.status
    }
}

extension Favorite: ProductType, @unchecked Sendable {
    var description: String {
        get { body }
        set { body = newValue }
    }
    var color: ProductColor? {
        get { nil }
        set {  }
    }
}
