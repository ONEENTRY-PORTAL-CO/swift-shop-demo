//
//  Sticker.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 01.03.2024.
//

import Foundation
import OneEntry

struct Sticker: Equatable, Codable, Hashable {
    var title: String
    var icon: URL?
    var value: StickerValue?
}

extension Sticker {
    enum StickerValue: String, Codable {
        case newArrivals
        case bestSeller
        case promotion
        case dayOffer
        
        var direction: ProductsProcessViewModel.SortDirection {
            switch self {
                case .newArrivals:
                        .newArrivals
                case .bestSeller:
                        .bestSeller
                case .promotion:
                        .promotions
                case .dayOffer:
                        .dayOffer
            }
        }
    }
}

extension Sticker {
    init?(from list: OneEntryList) {
        self.title = list.title
        self.value = .init(rawValue: list.value)
    }
}

extension Sticker {
    static let bestSeller = Sticker(title: "Best Seller",
                                    icon: URL(string: "https://sdk-sample.oneentry.cloud/cloud-static/files/project/page/attribute-settings/image/Best-Seller.svg")
    )
}
