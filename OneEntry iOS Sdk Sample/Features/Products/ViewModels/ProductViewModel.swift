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
import Combine

@MainActor
final class ProductViewModel: ObservableObject {
    @Published var product: any ProductType
    
    @Published private(set) var similar: FetchingResult<Set<AnyProduct>> = .loading
    @Published private(set) var set: FetchingResult<ProductSet> = .loading
    @Published private(set) var related: FetchingResult<[AnyProduct]> = .loading
    
    private var cancellable: Set<AnyCancellable> = []
    
    init(product: any ProductType) {
        self.product = product
        
        $product
            .sink { [weak self] new in
                let old = self?.product as? AnyProduct
                let new = new as? AnyProduct
                let similar = self?.similar.value
                
                if let old, let new, var similar, new != old {
                    similar.remove(new)
                    similar.insert(old)
                    
                    self?.similar = .success(similar)
                }
            }
            .store(in: &cancellable)
    }
    
    func fetch() async {
        do {
            let blocks = try await CatalogService.shared
                .blocks(for: product.id)
            
            async let similar: () = fetchSimilar()
            async let set: () = fetchSimilarSet(blocks: blocks)
            async let related: () = fetchRelated(blocks: blocks)
            
            _ = await (similar, set, related)
        } catch {
            SwiftyBeaver.error(error)
            
            withAnimation {
                self.similar = .failure(error)
                self.set = .failure(error)
            }
        }
    }
    
    private func fetchSimilar() async {
        do {
            let langCode = Locale.selected.localeCode
            let similar = try await CatalogService.shared
                .relatedProducts(product: product.id, langCode: langCode)
                .items
                .compactMap { AnyProduct(from: $0) }
            
            withAnimation {
                self.similar = .success(Set(similar))
            }
        } catch {
            SwiftyBeaver.error(error)
            
            withAnimation {
                self.similar = .failure(error)
            }
        }
    }
    
    private func fetchRelated(blocks: [OneEntryBlock]) async {
        do {
            let langCode = Locale.selected.localeCode
            let similar = blocks.first { $0.identifier.contains("related-products") }
            
            guard let similar else { throw FetchingError.relatedBlockNotFound }
            
            let products = try await BlocksService
                .shared
                .products(similar.identifier, langCode: langCode)
                .items
                .compactMap { AnyProduct(from: $0) }
            
            withAnimation {
                self.related = .success(products)
            }
        } catch {
            SwiftyBeaver.error(error)
            
            withAnimation {
                self.related = .failure(error)
            }
        }
    }
    
    private func fetchSimilarSet(blocks: [OneEntryBlock]) async {
        do {
            let set = try await processSimilarSet(blocks: blocks)
            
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
    
    nonisolated private func processSimilarSet(blocks: [OneEntryBlock]) async throws -> ProductSet {
        let sets = blocks.first(where: { $0.identifier.contains("similar_sets") })
        
        guard let sets else { throw FetchingError.setBlockNotFound }
        
        let langCode = Locale.selected.localeCode
        let similar = try await BlocksService.shared
            .similarProducts(sets.identifier, langCode: langCode)
            .items
            .filter { product in
                let skus = product.sku?.components(separatedBy: ".")
                
                return skus?.count == 2
            }
            .randomElement()
        
        guard let similar, let sku = similar.sku else { throw FetchingError.similarSetNotFound }
        
        let skus = sku.components(separatedBy: ".")
        
        let products: [AnyProduct] = await withTaskGroup(of: AnyProduct?.self) { group in
            for sku in skus {
                group.addTask {
                    let product = try? await CatalogService.shared
                        .products(langCode: langCode) {
                            OneEntryFilter(attributeMarker: "sku", conditionMarker: .eq, conditionValue: sku)
                        }
                        .items
                        .compactMap { AnyProduct(from: $0) }
                        .first
                    
                    return product
                }
            }
                                        
            return await group.reduce(into: []) { result, product in
                if let product {
                    result.append(product)
                }
            }
        }
        
        guard products.count >= 2 else { throw FetchingError.similarSetProductsNotFound }
        guard let set = ProductSet(from: similar, products: products) else { throw FetchingError.rawSimilarSet }
        
        return set
    }
}

extension ProductViewModel {
    enum FetchingError: String, LocalizedError {
        case coloredBlockNotFound = "Block, not found for grouping products by color"
        case setBlockNotFound = "The block designed to search for profitable sets was not found"
        case similarSetNotFound = "No set found that could be used as a recommendation"
        case similarSetProductsNotFound = "It was possible to get the recommended set, but its products were not found or do not exist"
        case rawSimilarSet = "Failed to process the recommended set"
        case relatedBlockNotFound = "Related block not found"
        
        var errorDescription: String? { rawValue }
    }
}
