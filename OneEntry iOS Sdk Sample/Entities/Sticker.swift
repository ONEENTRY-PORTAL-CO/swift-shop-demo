//
//  Sticker.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 01.03.2024.
//

import Foundation
import OneEntry

struct Sticker: Equatable, Codable, Hashable, Identifiable {
    var id: UUID = .init()
    var title: String
    var icon: URL?
}

extension Sticker {
    init?(from list: OneEntryList) {
        self.title = list.title        
        
        if let link = list.extended?.imageValue?.downloadLink {
            self.icon = .init(string: link)
        }
    }
}

extension Sticker {
    static let bestSeller = Sticker(
        title: "Best Seller",
        icon: URL(string: "https://sdk-sample.oneentry.cloud/cloud-static/files/project/page/attribute-settings/image/Best-Seller.svg")
    )
}
