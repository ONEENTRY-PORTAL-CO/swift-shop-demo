//
//  CategoryViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 26.04.2024.
//

import Foundation
import FetchingResult
import Combine
import SwiftUI
import SwiftyBeaver

@preconcurrency import OneEntryShared
import OneEntryCore
import OneEntryCatalog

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
        let products = result.items().compactMap { AnyProduct(from: $0) }
        
        return (Int(result.total), products)
    }
    
    @DSLBuilder<ConditionBlock>
    private func filters() -> [ConditionBlock] {
        if let filter {
            if let min = filter.price?.min {
                ConditionBlock(
                    attributeMarker: "price",
                    conditionMarker: .greaterThen,
                    conditionValue: .init(double: min)
                )
            }
            
            if let max = filter.price?.max {
                ConditionBlock(
                    attributeMarker: "price",
                    conditionMarker: .lessThen,
                    conditionValue: .init(double: max)
                )
            }
            
            if let color = filter.color {
                ConditionBlock(
                    attributeMarker: "color",
                    conditionMarker: .in,
                    conditionValue: .init(string: color.value)
                )
            }
            
            if let sticker = filter.sticker {
                ConditionBlock(
                    attributeMarker: "stickers",
                    conditionMarker: .in,
                    conditionValue: .init(string: sticker.value)
                )
            }
        }
    }
    
    private func fetchResult() async throws -> Result<Product> {
        let langCode = Locale.selected.identifier
        let filters = filters()
        
        return if category == .all {
            try await CatalogService.shared
                .all(
                    offset: offset,
                    limit: limit,
                    sortKey: sort?.key,
                    sortOrder: sort?.direction ?? .desc,
                    langCode: langCode,
                    filter: {
                        for filter in filters {
                            filter
                        }
                    }
                )
        } else {
            try await CatalogService.shared
                .byPage(
                    url: category.url,
                    offset: offset,
                    limit: limit,
                    sortKey: sort?.key,
                    sortOrder: sort?.direction ?? .desc,
                    langCode: langCode,
                    filter: {
                        for filter in filters {
                            filter
                        }
                    }
                )
        }
    }
}
