//
//  Sticker.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 01.03.2024.
//

import Foundation
import OneEntry

struct Sticker: Codable, Identifiable, Sendable {
    var id: UUID = .init()
    var title: String
    var value: String
    var icon: URL?
}

extension Sticker: Hashable {
    static func == (lhs: Sticker, rhs: Sticker) -> Bool {
        lhs.title == rhs.title &&
        lhs.value == rhs.value &&
        lhs.icon == rhs.icon
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(title)
        hasher.combine(value)
        hasher.combine(icon)
    }
}

extension Sticker {
    init?(from list: OneEntryList) {
        self.title = list.title        
        self.value = list.value
        
        if let link = list.extended?.imageValue?.downloadLink {
            self.icon = link
        }
    }
}

extension Sticker {
    static let bestSeller = Sticker(
        title: "Best Seller",
        value: "best_seller",
        icon: URL(string: "https://sdk-sample.oneentry.cloud/cloud-static/files/project/page/attribute-settings/image/Best-Seller.svg")
    )
}
