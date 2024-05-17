//
//  CategoryViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 26.04.2024.
//

import Foundation
import FetchingResult
import OneEntry
import Combine
import SwiftUI
import SwiftyBeaver

@MainActor
final class CategoryViewModel: ObservableObject {
    let category: Category
    
    @Published var sort: Sort? = nil
    @Published var filter: Filter? = nil
    
    @Published private(set) var total: Int?
    
    @Published private(set) var products: [Product]? = nil
    @Published private(set) var limit = 30
    @Published private(set) var offset = 0
    @Published private(set) var hasMore = true
    
    private var cancellable: Set<AnyCancellable> = []
    
    init(_ category: Category, sort: Sort? = nil, filter: Filter? = nil) {
        self.category = category
        self.sort = sort
        self.filter = filter
    }
    
    /// Calculates how many elements will be loaded at the next constipation
    ///
    /// Used to get the quantity of ProductsPlaceholder
    var quantity: Int {
        guard let total, let count = products?.count else { return limit }
        
        let remainder = max(0, total - count)
        
        return remainder <= limit ? remainder : limit
    }
    
    func fetch(replace: Bool = false) async {
        do {
            if replace {
                self.hasMore = true
                self.offset = 0
                self.total = nil
            }
            
            let result = try await fetchedResult
            let products = await result.items.asProducts
            let hasMore = result.total - offset > 0
            
            withAnimation {
                self.total = result.total
                self.offset += limit
                self.hasMore = hasMore
                
                if self.products == nil || replace {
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
    
    func reset() {
        self.hasMore = true
        self.offset = 0
        self.total = nil
        self.products = nil
    }
    
    private var fetchedResult: OneEntryResult<OneEntryProduct> {
        get async throws {
            if let filter {
                let urls: [String] = category == .all ? [] : [ category.url ]
                
                return try await CatalogService.shared
                    .filterProducts(
                        offset: offset,
                        limit: limit,
                        langCode: "en_US",
                        sortOrder: sort?.direction,
                        sortKey: sort?.key) {
                            if let min = filter.price?.min {
                                OneEntryFilter(attributeMarker: "price", conditionMarker: .mth, conditionValue: min, pageUrl: urls)
                            }
                            
                            if let max = filter.price?.max {
                                OneEntryFilter(attributeMarker: "price", conditionMarker: .lth, conditionValue: max, pageUrl: urls)
                            }
                            
                            if let color = filter.color {
                                OneEntryFilter(attributeMarker: "color", conditionMarker: .in, conditionValue: color.value, pageUrl: urls)
                            }
                            
                            if let sticker = filter.sticker {
                                OneEntryFilter(attributeMarker: "sticker", conditionMarker: .in, conditionValue: sticker.value, pageUrl: urls)
                            }
                        }
            }
            
            if category != .all {
                return try await CatalogService.shared
                    .products(
                        page: category.url,
                        offset: offset,
                        limit: limit,
                        langCode: "en_US",
                        sortKey: sort?.key,
                        sortOrder: sort?.direction
                    )
            }
            
            return try await CatalogService.shared
                .products(
                    offset: offset,
                    limit: limit,
                    langCode: "en_US",
                    sortKey: sort?.key,
                    sortOrder: sort?.direction
                )
        }
    }
}
