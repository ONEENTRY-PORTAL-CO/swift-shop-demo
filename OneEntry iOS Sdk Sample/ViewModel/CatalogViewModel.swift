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
    let filterModel: FilterViewModel
    
    @Published var category: Category = .all
    @Published var sort: Sort? = nil
    
    @Published private(set) var categories: [Category] = [.all]
        
    private var cancellable: Set<AnyCancellable> = []
    
    init(categories: [Category]) {
        self.filterModel = .init(min: 0, max: 1000)
        self.categories += categories
    }
}
