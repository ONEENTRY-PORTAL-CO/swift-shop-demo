//
//  Product+Status.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 15.05.2024.
//

import Foundation
import OneEntry

extension [OneEntryProduct] {
    var asProducts: [Product] {
        get async {
            let statuses = try? await CatalogService.shared
                .productStatuses
                .compactMap { ProductStatus(from: $0) }
                        
            return self.compactMap { product in
                guard let status = statuses?.first(where: { $0.id == product.statusId }) else { return Product(from: product) }
                
                return Product(from: product, status: status)
            }
        }
    }
}
