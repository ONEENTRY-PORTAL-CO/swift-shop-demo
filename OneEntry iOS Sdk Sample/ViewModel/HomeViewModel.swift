//
//  HomeViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import Foundation

final class HomeViewModel: ObservableObject {
    @Published var category: CategoriesBlock?
    
    @Published private(set) var recent: [RecentBlock]
    @Published private(set) var categories: [CategoriesBlock]
    @Published private(set) var content: [ContentBlock]
    
    init(from result: HomeResult) {
        self.recent = result.recent
        self.categories = result.categories
        self.content = result.content
        
        self.category = result.categories.first
    }
}
