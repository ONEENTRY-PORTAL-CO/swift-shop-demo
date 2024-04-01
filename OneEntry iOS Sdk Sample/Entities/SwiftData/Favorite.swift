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
    var image: URL?
    var sticker: Sticker?
    var color: ProductColor?
    
    init(from product: any ProductType) {
        self.id = product.id
        self.title = product.title
        self.body = product.description
        self.price = product.price
        self.rate = product.rate
        self.image = product.image
        self.sticker = product.sticker
        self.color = product.color
    }
}

extension Favorite: ProductType {
    var description: String { body }
}
