//
//  FeaturedViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 05.04.2024.
//

import Foundation
import OneEntry
import SwiftyBeaver
import SwiftUI

@MainActor
final class FeaturedViewModel: ObservableObject {
    let product: any ProductType
    
    @Published private(set) var limit = 30
    @Published private(set) var offset = 0
    @Published private(set) var total: Int?
    @Published private(set) var products: [Product]? = nil
    
    init(product: any ProductType, limit: Int = 30, offset: Int = 0, total: Int? = nil) {
        self.product = product
        self.limit = limit
        self.offset = offset
        self.total = total
    }
    
    var hasMore: Bool {
        guard let total else { return true }
        
        return offset < total
    }
    
    func fetch() async {
        do {
            let id = product.id
            var offset = offset
            var limit = limit
            // TODO: Нужно убрать костыль в Xcode 16 beta 4
            
            let blocks = try await CatalogService.shared
                .blocks(for: id)
            
            let similar = blocks.first { $0.identifier.contains("related-products") }
            
            guard let similar else { throw FetchingError.relatedBlockNotFound }
            
            let result = try await BlocksService
                .shared
                .products(similar.identifier, offset: offset, limit: limit, langCode: "en_US")
            
            let products = result
                .items
                .compactMap { Product(from: $0) }
            
            self.total = result.total
            self.offset += limit
            
            withAnimation {
                if self.products == nil {
                    self.products = products
                } else {
                    self.products! += products
                }
            }
            
            if !hasMore {
                throw PaginationError.paginationEnd
            }
        } catch {
            SwiftyBeaver.error(error)
            
            withAnimation {
                products = products ?? []
            }
        }
    }
}

extension FeaturedViewModel {
    enum FetchingError: String, LocalizedError, Sendable {
        case relatedBlockNotFound = "Related block not found"
        
        var errorDescription: String? { rawValue }
    }
}
