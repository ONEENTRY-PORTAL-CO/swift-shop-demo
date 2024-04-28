//
//  CatalogReceiver.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import Foundation
import SwiftyBeaver
import OneEntry
import FetchingResult

@MainActor
final class CatalogReceiver {
    @Published private(set) var result: FetchingResult<CatalogResult> = .loading
    
    func fetch() async {
        do {        
            async let products = CatalogService.shared
                .products(langCode: "en_US")
                .items
                .compactMap { Product(from: $0) }
            
            async let categories = fetchCategories()
            
            let result = try await CatalogResult(products: products, categories: categories)
            
            self.result = .success(result)
            
        } catch {
            SwiftyBeaver.error(error)
            
            result = .failure(error)
        }
    }
    
    private func fetchCategories() async throws -> [Category] {
        let categories = try await PagesService.shared
            .children(for: "catalog", langCode: "en_US")
                        
        return await withTaskGroup(of: Category?.self) { group in
//            for category in categories {
//                group.addTask {
//                    let products = try? await CatalogService.shared
//                        .products(page: category.id, langCode: "en_US")
//                        .items
//                        .compactMap { Product(from: $0) }
//                    
//                    guard let products else { return nil }
//                            
//                    return .init(from: category, products: products)
//                }
//            }
            
            var result: [Category] = []
            for await category in group {
                if let category {
                    result.append(category)
                }
            }
            
            return result
        }
    }
}
