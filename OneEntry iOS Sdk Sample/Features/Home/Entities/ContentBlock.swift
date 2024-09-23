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
    var image: URL?
}

extension ContentBlock {
    init?(from block: OneEntryBlock) {
        let langCode = Locale.selected.identifier
        
        let link = block
            .attributeValues?[langCode]
            .item_img?
            .imageValues?
            .first?
            .downloadLink
                
        let image = block.attributeValues?[langCode]
            .bg?
            .imageValues?
            .first?
            .downloadLink
        
        guard let image, link == nil else { return nil }
        
        self.id = block.id
        self.image = .init(string: image)
    }
}

extension ContentBlock {
    static let bestSeller = ContentBlock(id: 0, image: URL(string: "https://sdk-sample.oneentry.cloud/cloud-static/files/project/page/4/image/Banner.png"))
}
