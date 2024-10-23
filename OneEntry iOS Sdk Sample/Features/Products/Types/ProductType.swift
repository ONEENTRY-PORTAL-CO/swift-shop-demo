//
//  ProductType.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import Foundation
import SwiftUI

protocol ProductType: Identifiable, Hashable {
    var id: Int { get set }
    var title: String { get set }
    var description: String { get set }
    var price: Double { get set }
    var currency: String { get set }
    var sale: Double? { get set }
    var rate: Double { get set }
    var image: URL? { get set }
    var status: ProductStatus { get set }
    var sticker: Sticker? { get set }
    var colors: [ProductColor] { get set }
}
