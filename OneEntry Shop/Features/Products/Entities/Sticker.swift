//
//  Sticker.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 01.03.2024.
//

import Foundation

import OneEntryShared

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
    init?(from list: ListRow) {
        self.title = list.title
        self.value = list.value
        
        let link = try? list.extended?.valueAsImages().first?.downloadLink
        
        if let link {
            self.icon = URL(string: link)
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
