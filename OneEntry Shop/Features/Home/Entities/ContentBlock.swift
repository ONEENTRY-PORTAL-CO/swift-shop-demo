//
//  ContentBlock.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 01.03.2024.
//

import Foundation

import OneEntryShared

struct ContentBlock: Identifiable {
    var id: Int
    var title: String
    var template: BlockTemplate
    var image: URL?
}

extension ContentBlock {
    init?(from block: Block) {
        guard let template = BlockTemplate(from: block) else { return nil }
        
        if case .vertical = template {
            return nil
        }
        
        let langCode = Locale.selected.identifier
        
        let title: String? = if case .youtube(_) = template {
            ""
        } else {
            try? block.attributeValues[langCode]?["title"]?
                .valueAsString()
        }
                
        let image = try? block.attributeValues[langCode]?["bg"]?
            .valueAsImages()
            .first?
            .downloadLink
        
        guard let image, let title else { return nil }
        
        self.id = Int(block.id)
        self.image = URL(string: image)
        self.title = title
        self.template = template
    }
}

extension ContentBlock {
    static let bestSeller = ContentBlock(
        id: 0,
        title: "Best Seller",
        template: .horizontal(sticker: .bestSeller),
        image: .init(string: "https://sdk-sample.oneentry.cloud/cloud-static/files/project/page/4/image/Banner.png")
    )
}
