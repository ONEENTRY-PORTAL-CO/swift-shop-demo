//
//  ContentBlock.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 01.03.2024.
//

import Foundation
import OneEntry

struct ContentBlock: Identifiable {
    var id: Int
    var title: String
    var template: BlockTemplate
    var image: URL?
}

extension ContentBlock {
    init?(from block: OneEntryBlock) {
        guard let template = BlockTemplate(from: block) else { return nil }
        
        if case .vertical = template {
            return nil
        }
        
        let langCode = Locale.selected.identifier
        
        let title: String? = if case .youtube(_) = template {
            ""
        } else {
            block.attributeValues?[langCode]
                .title?
                .stringValue
        }
                
        let image = block.attributeValues?[langCode]
            .bg?
            .imageValues?
            .first?
            .downloadLink
        
        guard let image, let title else { return nil }
        
        self.id = block.id
        self.image = .init(string: image)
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
