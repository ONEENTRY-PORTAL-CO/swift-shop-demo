//
//  FeaturedProductViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 10/21/24.
//

import Foundation
import SwiftyBeaver

@preconcurrency import OneEntryShared
import OneEntryCatalog

@MainActor
final class FeaturedProductsViewModel: PaginationObject<AnyProduct>, ObservableObject {
    let parent: any ProductType
    
    init(_ parent: any ProductType) {
        self.parent = parent
    }
    
    override func newPage() async throws -> (total: Int, items: [AnyProduct]) {
        let langCode = Locale.selected.identifier
        let blocks = try await CatalogService.shared.blocks(id: Int32(parent.id))
        let featuredBlock = blocks.first(where: { $0.templateIdentifier == "similiar" })
        
        guard let featuredBlock else { throw FetchingError.featuredBlockNotFound }
        
        let result = try await CatalogService.shared
            .similarByBlock(
                marker: featuredBlock.identifier,
                offset: Int32(offset),
                limit: Int32(limit),
                langCode: langCode
            )
                    
        let products = result.items().compactMap { AnyProduct(from: $0) }
        
        return (Int(result.total), products)
    }
}

extension FeaturedProductsViewModel {
    enum FetchingError: String, LocalizedError {
        case featuredBlockNotFound = "Featured block not found"
        
        var errorDescription: String? { rawValue }
    }
}
