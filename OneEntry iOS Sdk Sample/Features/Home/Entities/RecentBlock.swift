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
    var template: BlockTemplate
    var background: URL?
    var content: URL?
    var sticker: Sticker?
}

extension RecentBlock {
    init?(from block: OneEntryBlock) {
        guard let template = BlockTemplate(from: block), case .vertical = template else { return nil }
        
        let langCode = Locale.selected.identifier
        
        let background = block
            .attributeValues?[langCode]
            .bg?
            .imageValues?
            .first?
            .downloadLink
        
        let title = block
            .localizeInfos?[langCode]?
            .title
        
        let content = block
            .attributeValues?[langCode]
            .item_img?
            .imageValues?
            .first?
            .downloadLink
        
        let sticker = block
            .attributeValues?[langCode]
            .stickers?
            .listValues?
            .first
        
        guard let background, let title, let content else { return nil }
                
        self.id = block.id
        self.title = title
        self.background = .init(string: background)
        self.content = .init(string: content)
        self.template = template
        
        if let sticker {
            self.sticker = .init(from: sticker)
        }
    }
}

extension RecentBlock {
    static let bestSeller = RecentBlock(
        id: 1,
        title: "BEST SELLER",
        template: .horizontal(sticker: .bestSeller),
        background: URL(
            string: "https://sdk-sample.oneentry.cloud/cloud-static/files/project/page/1/image/Background.png"
        ),
        content: URL(
            string: "https://sdk-sample.oneentry.cloud/cloud-static/files/project/page/1/image/Content.png"
        ),
        sticker: .bestSeller
    )
}
