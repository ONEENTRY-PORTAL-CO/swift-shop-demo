//
//  HomeReceiver.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 01.03.2024.
//

import Foundation
import os.log
import FetchingResult

@preconcurrency import OneEntryShared

@MainActor
final class HomeReceiver {
    @Published private(set) var content: FetchingResult<ContentResult> = .loading
    @Published private(set) var images: FetchingResult<ImagesResult> = .loading
    
    let logger = Logger(subsystem: "OneEntry Shop", category: "home")
    
    func fetch() async {
        async let logo: () = fetchImages()
        async let content: () = fetchContent()
        
        _ = await (logo, content)
    }
        
    private func fetchImages() async {
        do {
            let langCode = Locale.selected.identifier
            let block = try await BlockService.shared
                .byMarker(marker: "home_banner", langCode: langCode)
                        
            let lightBackground = try? block
                .attributeValues[langCode]?["banner"]?
                .valueAsImages()
                .first
            
            let darkBackground = try? block
                .attributeValues[langCode]?["banner-dark"]?
                .valueAsImages()
                .first
            
            let lightLogo = try? block
                .attributeValues[langCode]?["logo"]?
                .valueAsImages()
                .first
            
            let darkLogo = try? block
                .attributeValues[langCode]?["logo-dark"]?
                .valueAsImages()
                .first
            
            var result = ImagesResult()
            
            if let lightBackground {
                result.header.light = URL(string: lightBackground.downloadLink)
            }
            
            if let darkBackground {
                result.header.dark = URL(string: darkBackground.downloadLink)
            }
            
            if let darkLogo {
                result.logo.dark = URL(string: darkLogo.downloadLink)
            }
            
            if let lightLogo {
                result.logo.light = URL(string: lightLogo.downloadLink)
            }
            
            images = .success(result)
            
        } catch {
            logger.error("\(error.localizedDescription)")
            
            self.images = .failure(error)
        }
    }
    
    private func fetchContent() async {
        do {
            let langCode = Locale.selected.identifier
            
            let recentBlock = try await PagesService.shared
                .blocks(url: "home", langCode: langCode)
            
            let recent = recentBlock
                .compactMap { RecentBlock(from: $0) }
            
            async let categories = PagesService.shared
                .children(url: "category", langCode: langCode)
                .compactMap { Category(from: $0) }
            
            let content = recentBlock
                .compactMap { ContentBlock(from: $0) }
            
            let result = try await ContentResult(
                recent: recent,
                categories: [.all] + categories,
                content: content
            )
            
            self.content = .success(result)
            
        } catch {
            logger.error("\(error.localizedDescription)")
            
            self.content = .failure(error)
        }
    }
}
