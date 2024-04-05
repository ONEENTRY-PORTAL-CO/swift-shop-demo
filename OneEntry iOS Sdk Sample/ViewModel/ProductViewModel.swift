//
//  ProductViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 01.04.2024.
//

import Foundation
import FetchingResult
import SwiftyBeaver
import OneEntry
import SwiftUI

@MainActor
final class ProductViewModel: ObservableObject {
    @Published var product: any ProductType
    
    @Published private(set) var similar: FetchingResult<[Product]> = .loading
    @Published private(set) var set: FetchingResult<ProductSet> = .loading
    
    init(product: any ProductType) {
        self.product = product
    }
    
    func fetch() async {
        do {
            let blocks = try await CatalogService.shared
                .blocks(for: product.id)
            
            async let similar: () = fetchSimilar(blocks: blocks)
            async let set: () = fetchSimilarSet(blocks: blocks)
            
            _ = await (similar, set)
        } catch {
            SwiftyBeaver.error(error)
            
            withAnimation {
                self.similar = .failure(error)
                self.set = .failure(error)
            }
        }
    }
    
    private func fetchSimilar(blocks: [OneEntryBlock]) async {
        do {
            let colored = blocks.first(where: { $0.identifier.contains("colored_block") })
            
            guard let colored else { throw FetchingError.coloredBlockNotFound }
            
            let similar = try await BlocksService.shared
                .similarProducts(colored.identifier, langCode: "en_US")
                .items
                .compactMap { Product(from: $0) }
            
            withAnimation {
                self.similar = .success(similar)
            }
        } catch {
            SwiftyBeaver.error(error)
            
            withAnimation {
                self.similar = .failure(error)
            }
        }
    }
    
    private func fetchSimilarSet(blocks: [OneEntryBlock]) async {
        do {
            let sets = blocks.first(where: { $0.identifier.contains("similar_sets") })
            
            guard let sets else { throw FetchingError.setBlockNotFound }
            
            let similar = try await BlocksService.shared
                .similarProducts(sets.identifier, langCode: "en_US")
                .items
                .filter { product in
                    let skus = product.sku?.components(separatedBy: ".")
                    
                    return skus?.count == 2
                }
                .randomElement()
            
            guard let similar, let sku = similar.sku else { throw FetchingError.similarSetNotFound }
            
            let skus = sku.components(separatedBy: ".")
            
            let products: [Product] = await withTaskGroup(of: Product?.self) { group in
                for sku in skus {
                    group.addTask {
                        let product = try? await CatalogService.shared
                            .filterProducts(langCode: "en_US") {
                                OneEntryFilter(attributeMarker: "sku", conditionMarker: .eq, conditionValue: sku)
                            }
                            .items
                            .compactMap { Product(from: $0) }
                            .first
                        
                        return product
                    }
                }
                
                var result: [Product] = []
                for await product in group {
                    if let product {
                        result.append(product)
                    }
                }
                
                return result
            }
            
            guard products.count >= 2 else { throw FetchingError.similarSetProductsNotFound }
            guard let set = ProductSet(from: similar, products: products) else { throw FetchingError.rawSimilarSet }
            
            withAnimation {
                self.set = .success(set)
            }
            
        } catch {
            SwiftyBeaver.error(error)
            
            withAnimation {
                set = .failure(error)
            }
        }
    }
}

extension ProductViewModel {
    enum FetchingError: String, LocalizedError {
        case coloredBlockNotFound = "Block, not found for grouping products by color"
        case setBlockNotFound = "The block designed to search for profitable sets was not found"
        case similarSetNotFound = "No set found that could be used as a recommendation"
        case similarSetProductsNotFound = "It was possible to get the recommended set, but its products were not found or do not exist"
        case rawSimilarSet = "Failed to process the recommended set"
        
        var errorDescription: String? { rawValue }
    }
}
