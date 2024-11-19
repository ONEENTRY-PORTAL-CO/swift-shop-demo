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
final class CategoryViewModel: PaginationObject<AnyProduct>, ObservableObject {
    let category: Category
    
    @Published var sort: Sort? = nil
    @Published var filter: Filter? = nil
    
    private var cancellable: Set<AnyCancellable> = []
    
    init(_ category: Category) {
        self.category = category
        
        super.init()
        
        NotificationCenter.default
            .publisher(for: Locale.localeDidChangeNotification)
            .sink { [weak self] _ in
                self?.reset()
            }
            .store(in: &cancellable)
    }
        
    override func newPage() async throws -> (total: Int, items: [AnyProduct]) {
        let result = try await fetchResult()
        let products = result.items.compactMap { AnyProduct(from: $0) }
        
        return (result.total, products)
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
