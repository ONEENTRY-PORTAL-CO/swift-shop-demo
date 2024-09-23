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
            let langCode = Locale.selected.identifier
            let block = try await BlocksService
                .shared
                .block("home_banner", langCode: langCode)
                        
            let lightBackground = block
                .attributeValues?[langCode]
                .banner?
                .imageValues?
                .first
            
            let darkBackground = block
                .attributeValues?[langCode][dynamicMember: "banner-dark"]?
                .imageValues?
                .first
            
            let lightLogo = block
                .attributeValues?[langCode]
                .logo?
                .imageValues?
                .first
            
            let darkLogo = block
                .attributeValues?[langCode][dynamicMember: "logo-dark"]?
                .imageValues?
                .first
            
            var result = ImagesResult()
            
            if let lightBackground {
                result.header.light = .init(string: lightBackground.downloadLink)
            }
            
            if let darkBackground {
                result.header.dark = .init(string: darkBackground.downloadLink)
            }
            
            if let darkLogo {
                result.logo.dark = .init(string: darkLogo.downloadLink)
            }
            
            if let lightLogo {
                result.logo.light = .init(string: lightLogo.downloadLink)
            }
            
            images = .success(result)
            
        } catch {
            SwiftyBeaver.error(error)
            
            self.images = .failure(error)
        }
    }
    
    private func fetchContent() async {
        do {
            let langCode = Locale.selected.identifier
            
            let recentBlock = try await PagesService.shared
                .blocks(page: "home", langCode: langCode)
            
            async let recent = recentBlock
                .compactMap { RecentBlock(from: $0) }
            
            async let categories = PagesService.shared
                .children(for: "category", langCode: langCode)
                .compactMap { Category(from: $0) }
            
            async let content = recentBlock
                .compactMap { ContentBlock(from: $0) }
            
            let result = try await ContentResult(
                recent: recent,
                categories: [.all] + categories,
                content: content
            )
            
            self.content = .success(result)
            
        } catch {
            SwiftyBeaver.error(error)
            
            self.content = .failure(error)
        }
    }
}
