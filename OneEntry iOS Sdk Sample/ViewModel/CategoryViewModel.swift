//
//  CategoryViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 26.04.2024.
//

import Foundation
import FetchingResult
import OneEntry
import SwiftUI
import SwiftyBeaver

@MainActor
final class CategoryViewModel: ObservableObject {
    let category: Category
    
    @Published private(set) var total: Int?
    
    @Published private(set) var products: [Product]? = nil
    @Published private(set) var limit = 30
    @Published private(set) var offset = 0
    @Published private(set) var hasMore = true
    
    init(_ category: Category) {
        self.category = category
    }
            
    
    /// Calculates how many elements will be loaded at the next constipation
    ///
    /// Used to get the quantity of ProductsPlaceholder
    var quantity: Int {
        guard let total, let count = products?.count else { return limit }
        
        let remainder = max(0, total - count)
        
        return remainder <= limit ? remainder : limit
    }
    
    func fetch() async {
        do {
            print(category.url, "paginate")
            
            let result = if category == .all {
                try await CatalogService.shared
                    .products(offset: offset, limit: limit, langCode: "en_US")
            } else {
                try await CatalogService.shared
                    .products(page: category.url, offset: offset, limit: limit, langCode: "en_US")
            }
            
            let products = result.items.compactMap { Product(from: $0) }
            
            self.total = result.total
            self.offset += limit
            self.hasMore = products.count > 0
            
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
