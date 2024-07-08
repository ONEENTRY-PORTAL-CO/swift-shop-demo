//
//  RecentBlock.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 01.03.2024.
//

import Foundation
import OneEntry

struct RecentBlock: Identifiable {
    var id: Int
    var title: String
    var background: URL?
    var content: URL?
    var sticker: Sticker?
}

extension RecentBlock {
    init?(from block: OneEntryBlock) {
        let background = block
            .localizeAttribute("background", languageCode: "en_US")?
            .imageValues?
            .first?
            .downloadLink
        
        let title = block
            .localizeInfo(languageCode: "en_US")?
            .title
        
        let content = block
            .localizeAttribute("image", languageCode: "en_US")?
            .imageValues?
            .first?
            .downloadLink
        
        let sticker = block
            .localizeAttribute("sticker", languageCode: "en_US")?
            .listValues
        
        guard let background, let title, let content else { return nil }
                
        self.id = block.id
        self.title = title
        self.background = .init(string: background)
        self.content = .init(string: content)
        
        if let sticker {
            self.sticker = .init(from: sticker)
        }
    }
}

extension RecentBlock {
    static let bestSeller = RecentBlock(
        id: 1,
        title: "BEST SELLER",
        background: URL(
            string: "https://sdk-sample.oneentry.cloud/cloud-static/files/project/page/1/image/Background.png"
        ),
        content: URL(
            string: "https://sdk-sample.oneentry.cloud/cloud-static/files/project/page/1/image/Content.png"
        ),
        sticker: .bestSeller
    )
}
