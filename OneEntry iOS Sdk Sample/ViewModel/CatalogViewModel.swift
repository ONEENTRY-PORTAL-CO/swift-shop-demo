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
    let sortModel: ProductsProcessViewModel
    let filterModel: FilterViewModel
    
    @Published var category: Category = .all
    
    @Published private(set) var categories: [Category] = [.all]
        
    private var cancellable: Set<AnyCancellable> = []
    
    init(categories: [Category], sortModel: ProductsProcessViewModel = .init()) {
        self.sortModel = sortModel
        self.filterModel = .init(min: 0, max: 1000, sortModel: sortModel)
        self.categories += categories
    }
}
