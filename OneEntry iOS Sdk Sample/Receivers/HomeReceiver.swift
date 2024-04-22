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

@MainActor
final class HomeReceiver {
    @Published private(set) var content: FetchingResult<ContentResult> = .loading
    @Published private(set) var images: FetchingResult<ImagesResult> = .loading
    
    func fetch() async {
        async let logo: () = fetchImages()
        async let content: () = fetchContent()
        
        _ = await (logo, content)
    }
        
    private func fetchImages() async {
        do {
            let page = try await PagesService
                .shared
                .page(with: "home", langCode: "en_US")
                        
            let header = page.localizeAttribute("header", languageCode: "en_US")?.imageValues?.first
            let group = page.localizeAttribute("logo", languageCode: "en_US")?.imageValues
            let dark = group?.first { $0.filename.contains("dark") }
            let light = group?.first { $0.filename.contains("light") }
            
            var result = ImagesResult()
            
            if let header {
                result.header = .init(string: header.downloadLink)
            }
            
            if let dark {
                result.logo.dark = .init(string: dark.downloadLink)
            }
            
            if let light {
                result.logo.light = .init(string: light.downloadLink)
            }
            
            images = .success(result)
            
        } catch {
            SwiftyBeaver.error(error)
            
            self.images = .failure(error)
        }
    }
    
    private func fetchContent() async {
        do {
            async let recent = PagesService.shared
                .blocks(page: "recent", langCode: "en_US")
                .compactMap { RecentBlock(from: $0) }
            
            async let categories = processCategories()
                .compactMap { Category(from: $0) }
            
            async let content = PagesService.shared
                .blocks(page: "content", langCode: "en_US")
                .compactMap { ContentBlock(from: $0) }
            
            let result = try await ContentResult(recent: recent, categories: categories, content: content)
            
            self.content = .success(result)
                                    
        } catch {
            SwiftyBeaver.error(error)
            
            self.content = .failure(error)
        }
    }
    
    private func processCategories() async throws -> [OneEntryBlock] {
        let blocks = try await PagesService.shared.blocks(page: "categories", langCode: "en_US")
        
        return await withTaskGroup(of: OneEntryBlock.self) { group in
            for block in blocks {
                group.addTask {
                    let products = try? await BlocksService.shared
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
