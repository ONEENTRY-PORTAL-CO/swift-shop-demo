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
    let result: CatalogResult
    let sortModel: ProductsProcessViewModel
    let filterModel: FilterViewModel
    
    @Published private(set) var products: [Product]
    @Published private(set) var categories: [Category]
        
    private var cancellable: Set<AnyCancellable> = []
    
    init(from result: CatalogResult, sortModel: ProductsProcessViewModel = .init()) {
        let products = result.products
        let min = products.min(by: { $0.price < $1.price })?.price
        let max = products.max(by: { $0.price < $1.price })?.price
        
        self.sortModel = sortModel
        self.filterModel = .init(min: min ?? 0, max: max ?? 1000, sortModel: sortModel)
        self.result = result
        self.products = products
        self.categories = result.categories
        
        filterModel.$result
            .dropFirst()
            .receive(on: RunLoop.main)
            .sink { result in
                withAnimation {
                    switch result {
                        case .success(let products) where products.isEmpty:
                            self.products = self.cached
                            
                        case .success(let products) where !products.isEmpty:
                            self.products = products                                                    
                            
                        default:
                            break
                    }
                    
                    self.sort()
                }
            }
            .store(in: &cancellable)
        
        Publishers.CombineLatest(sortModel.$sort, sortModel.$category)
            .receive(on: RunLoop.main)
            .sink { sort, _ in
                withAnimation {
                    self.products = self.cached
                    self.sort()
                }
            }
            .store(in: &cancellable)
    }
    
    private var cached: [Product] {
        if let category = sortModel.category {
            category.products
        } else {
            result.products
        }
    }
    
    private func sort() {
        if let direction = sortModel.sort?.direction {
            products.sort(by: direction)
        }
    }
}
