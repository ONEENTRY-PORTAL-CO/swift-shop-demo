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
            await withTaskGroup(of: Product?.self) { group in
                for product in self {
                    group.addTask {
                        guard let statusID = product.statusId else { return nil }
                        
                        let result = try? await CatalogService.shared
                            .productStatus(with: statusID)
                        
                        guard let result, let status = ProductStatus(from: result) else { return nil }
                        
                        return Product(from: product, status: status)
                    }
                }
                  
                let ids = self.map(\.id)
                var result: [Product] = []
                for await product in group {
                    if let product {
                        result.append(product)
                    }
                }
                
                return result.sorted {
                    ids.firstIndex(of: $0.id)! < ids.firstIndex(of: $1.id)!
                }
            }
        }
    }
}
