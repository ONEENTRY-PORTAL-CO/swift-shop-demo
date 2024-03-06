//
//  CatalogViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import Foundation

@MainActor
final class CatalogViewModel: ObservableObject {
    @Published var category: Category?
    
    @Published private(set) var products: [Product]
    @Published private(set) var categories: [Category]
    
    init(from result: CatalogResult) {
        self.products = result.products
        self.categories = result.categories
    }
}
