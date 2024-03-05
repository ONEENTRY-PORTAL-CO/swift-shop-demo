//
//  HomeReceiver.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 01.03.2024.
//

import Foundation
import SwiftyBeaver
import OneEntry

struct HomeResult {
    var recent: [RecentBlock]
    var categories: [CategoriesBlock]
    var content: [ContentBlock]
}

final class HomeReceiver {
    @Published private(set) var result: FetchingResult<HomeResult> = .loading
    
    func fetch() async {
        do {
            async let recent = OneEntryPages.shared
                .blocks(page: "recent", langCode: "en_US")
                .compactMap { RecentBlock(from: $0) }
            
            async let categories = OneEntryPages.shared
                .blocks(page: "categories", langCode: "en_US")
                .compactMap { CategoriesBlock(from: $0) }
            
            async let content = OneEntryPages.shared
                .blocks(page: "content", langCode: "en_US")
                .compactMap { ContentBlock(from: $0) }
            
            let result = try await HomeResult(recent: recent, categories: categories, content: content)
            
            self.result = .success(result)
                                    
        } catch {
            SwiftyBeaver.error(error)
            
            self.result = .failure(error)
        }
    }
}
