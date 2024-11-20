//
//  BlockTemplate.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 9/25/24.
//

import Foundation
import OneEntry

enum BlockTemplate {
    case youtube(link: String)
    case horizontal(sticker: Sticker?)
    case vertical(sticker: Sticker?)
    
    init?(from block: OneEntryBlock) {
        guard let template = block.templateIdentifier else { return nil }
        
        let langCode = Locale.selected.identifier
        let link = block
            .attributeValues?[langCode]
            .link?
            .stringValue
        
        let stickerAttribute = block
            .attributeValues?[langCode]
            .stickers?
            .listValues?
            .first
        
        let sticker: Sticker? = stickerAttribute == nil ? nil : .init(from: stickerAttribute!)        
        
        let results: [String : Self] = [
            "item_card": .vertical(sticker: sticker),
            "new_arrivals": .horizontal(sticker: sticker),
            "youtube_home_block": link == nil ? .horizontal(sticker: nil) : .youtube(link: link!)
        ]
        
        guard let result = results[template] else { return nil }
        
        self = result
    }
}
