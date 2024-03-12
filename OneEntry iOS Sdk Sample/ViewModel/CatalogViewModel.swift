//
//  CatalogViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import Foundation
import SwiftUI
import Combine

@MainActor
final class CatalogViewModel: ObservableObject {
    private let result: CatalogResult
    private let sortModel: ProductsProcessViewModel
    
    @Published private(set) var products: [Product]
    @Published private(set) var categories: [Category]
        
    private var cancellable: Set<AnyCancellable> = []
    
    init(from result: CatalogResult, sortModel: ProductsProcessViewModel = .init()) {
        self.result = result
        self.sortModel = sortModel
        self.products = result.products
        self.categories = result.categories
        
        Publishers.CombineLatest(sortModel.$sort, sortModel.$category)
            .receive(on: RunLoop.main)
            .sink { sort, category in
                withAnimation {
                    self.products = if let category {
                        category.products
                    } else {
                        result.products
                    }
                    
                    if let direction = sort?.direction {
                        self.products.sort(by: direction)
                    }
                }
            }
            .store(in: &cancellable)
    }
}
