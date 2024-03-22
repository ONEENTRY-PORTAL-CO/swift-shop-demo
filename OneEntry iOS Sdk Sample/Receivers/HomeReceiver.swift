//
//  HomeReceiver.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 01.03.2024.
//

import Foundation
import SwiftyBeaver
import OneEntry
import FetchingResult

final class HomeReceiver {
    @Published private(set) var result: FetchingResult<HomeResult> = .loading
    
    func fetch() async {
        do {                        
            async let recent = OneEntryPages.shared
                .blocks(page: "recent", langCode: "en_US")
                .compactMap { RecentBlock(from: $0) }
            
            async let categories = processCategories()
                .compactMap { Category(from: $0) }
            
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
    
    private func processCategories() async throws -> [OneEntryBlock] {
        let blocks = try await OneEntryPages.shared.blocks(page: "categories", langCode: "en_US")
        
        return await withTaskGroup(of: OneEntryBlock.self) { group in
            for block in blocks {
                group.addTask {
                    let products = try? await OneEntryBlocks.shared
                        .products(block.identifier, langCode: "en_US")
                    
                    var block = block
                    block.products = products?.items
                    
                    return block
                }
            }
            
            var result: [OneEntryBlock] = []
            for await block in group {
                if block.products != nil {
                    result.append(block)
                }
            }
            
            return result
        }
    }
}
