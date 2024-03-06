//
//  ProductType.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import Foundation

protocol ProductType: Identifiable, Equatable {
    var id: Int { get }
    var title: String { get }
    var price: Double { get }
    var image: URL? { get }
    var sticker: Sticker? { get }
}
