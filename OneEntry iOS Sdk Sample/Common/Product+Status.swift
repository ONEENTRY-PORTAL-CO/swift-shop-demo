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
            let statuses = try? await CatalogService.shared.productStatuses
                        
            return self.compactMap { product in
                let result = statuses?.first { $0.id == product.id }
                
                guard let result, let status = ProductStatus(from: result) else { return Product(from: product) }
                
                return Product(from: product, status: status)
            }
        }
    }
}
