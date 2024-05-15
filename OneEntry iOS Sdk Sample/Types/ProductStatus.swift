//
//  ProductStatus.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 15.05.2024.
//

import Foundation
import OneEntry

struct ProductStatus: Identifiable, Codable, Hashable {
    var id: Int
    var title: String
    var identifier: String
}

extension ProductStatus: Equatable {
    static let available = ProductStatus(id: 0, title: "ADD TO CART", identifier: "available")
    static let unavailable = ProductStatus(id: 0, title: "PRE-ORDER", identifier: "unavailable")
    
    static func == (lhs: ProductStatus, rhs: ProductStatus) -> Bool {
        lhs.identifier == rhs.identifier
    }
    
    init?(from status: OneEntryProductStatus) {
        let title = status
            .localizeInfo(languageCode: "en_US")?
            .title
        
        guard let title else { return nil }
        
        self.id = status.id
        self.title = title
        self.identifier = status.identifier
    }
}
