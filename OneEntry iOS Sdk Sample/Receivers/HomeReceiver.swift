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
                .page(with: "home_header", langCode: "en_US")
                        
            let header = page.localizeAttribute("header", languageCode: "en_US")?.imageValues
            let group = page.localizeAttribute("logo", languageCode: "en_US")?.imageValues
            
            let darkBackground = header?.first { $0.filename.contains("dark") }
            let lightBackground = header?.first { $0.filename.contains("light") }
            
            let darkLogo = group?.first { $0.filename.contains("dark") }
            let lightLogo = group?.first { $0.filename.contains("light") }
            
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
            async let recent = PagesService.shared
                .blocks(page: "home_recent", langCode: "en_US")
                .compactMap { RecentBlock(from: $0) }
            
            async let categories = PagesService.shared
                .children(for: "catalog", langCode: "en_US")
                .compactMap { Category(from: $0) }
            
            async let content = PagesService.shared
                .blocks(page: "home_content", langCode: "en_US")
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
