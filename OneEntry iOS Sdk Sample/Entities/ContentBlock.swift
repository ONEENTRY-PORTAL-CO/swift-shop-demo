//
//  ContentBlock.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 01.03.2024.
//

import Foundation
import OneEntry

struct ContentBlock {
    var image: URL?
}

extension ContentBlock {
    init?(from block: OneEntryBlock) {
        guard let image = block.localizeAttribute("image", languageCode: "en_US")?.imageValues?.first?.downloadLink
        else { return nil }
        
        self.image = .init(string: image)        
    }
}

extension ContentBlock {
    static let bestSeller = ContentBlock(image: URL(string: "https://sdk-sample.oneentry.cloud/cloud-static/files/project/page/4/image/Banner.png"))
}
