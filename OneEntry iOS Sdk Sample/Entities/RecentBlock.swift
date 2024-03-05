//
//  RecentBlock.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 01.03.2024.
//

import Foundation
import OneEntry

struct RecentBlock {
    var id: Int
    var background: URL?
    var content: URL?
    var sticker: Sticker?
}

extension RecentBlock {
    init?(from block: OneEntryBlock) {
        guard let background = block.localizeAttribute("background", languageCode: "en_US")?.imageValues?.first?.downloadLink,
              let content = block.localizeAttribute("image", languageCode: "en_US")?.imageValues?.first?.downloadLink,
              let sticker = block.localizeAttribute("sticker", languageCode: "en_US")?.listValues
        else { return nil }
                
        self.id = block.id
        self.background = .init(string: background)
        self.content = .init(string: content)
        self.sticker = .init(from: sticker)
    }
}
