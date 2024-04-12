//
//  HomeViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import Foundation

final class HomeViewModel: ObservableObject {        
    @Published private(set) var recent: [RecentBlock]
    @Published private(set) var categories: [Category]
    @Published private(set) var content: [ContentBlock]
    
    init(from result: ContentResult) {
        self.recent = result.recent
        self.categories = result.categories
        self.content = result.content                
    }
}
