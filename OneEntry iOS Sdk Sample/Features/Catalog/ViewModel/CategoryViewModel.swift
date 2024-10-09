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
    
    @Published private(set) var products: [AnyProduct]? = nil
    @Published private(set) var quantity = 30
    @Published private(set) var limit = 30
    @Published private(set) var offset = 0
    @Published private(set) var hasMore = true
    
    private var cancellable: Set<AnyCancellable> = []
    
    init(_ category: Category) {
        self.category = category
        
        NotificationCenter.default
            .publisher(for: Locale.localeDidChangeNotification)
            .sink { [weak self] _ in
                self?.reset()
            }
            .store(in: &cancellable)
    }
        
    func fetch(replace: Bool = false) async {
        do {
            if replace {
                self.hasMore = true
                self.offset = 0
                self.total = nil
            }
                                
            let result = try await fetchResult()
            let products = result.items.compactMap { AnyProduct(from: $0) }
            
            withAnimation {
                self.total = result.total
                self.offset += limit
                
                if self.products == nil || replace {
                    self.products = products
                } else {
                    self.products! += products
                }
                
                self.quantity = max(0, result.total - offset)
                self.hasMore = quantity > 0
            }
            
            if !hasMore {
                throw PaginationError.paginationEnd
            }
            
        } catch {
            if let error = error as? PaginationError, error == .paginationEnd {
                SwiftyBeaver.info(error)
            } else {
                SwiftyBeaver.error(error)
            }
            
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
        self.quantity = 30
    }
    
    @ResultBuilder<OneEntryFilter>
    private func filters() -> [OneEntryFilter] {
        if let filter {
            if let min = filter.price?.min {
                OneEntryFilter(
                    attributeMarker: "price",
                    conditionMarker: .mth,
                    conditionValue: min
                )
            }
            
            if let max = filter.price?.max {
                OneEntryFilter(
                    attributeMarker: "price",
                    conditionMarker: .lth,
                    conditionValue: max
                )
            }
            
            if let color = filter.color {
                OneEntryFilter(
                    attributeMarker: "color",
                    conditionMarker: .in,
                    conditionValue: color.value
                )
            }
            
            if let sticker = filter.sticker {
                OneEntryFilter(
                    attributeMarker: "stickers",
                    conditionMarker: .in,
                    conditionValue: sticker.value
                )
            }
        }
    }
    
    private func fetchResult() async throws -> OneEntryResult<OneEntryProduct> {
        let langCode = Locale.selected.identifier
        
        return if category == .all {
            try await CatalogService.shared
                .products(
                    offset: offset,
                    limit: limit,
                    langCode: langCode,
                    sortKey: sort?.key,
                    sortOrder: sort?.direction,
                    filters: filters
                )
        } else {
            try await CatalogService.shared
                .products(
                    page: category.url,
                    offset: offset,
                    limit: limit,
                    langCode: langCode,
                    sortKey: sort?.key,
                    sortOrder: sort?.direction,
                    filters: filters
                )
        }
    }
}
