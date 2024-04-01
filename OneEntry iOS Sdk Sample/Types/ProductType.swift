//
//  ProductType.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import Foundation
import SwiftUI

protocol ProductType: Identifiable, Equatable {
    var id: Int { get }
    var title: String { get }
    var description: String { get }
    var price: Double { get }
    var rate: Double { get }
    var image: URL? { get }
    var sticker: Sticker? { get }
    var color: ProductColor? { get }
}

struct ProductColor: Equatable, Codable, Hashable {
    var title: String
    var hex: String
        
    var color: Color {
        .init(hex: hex)
    }
}
