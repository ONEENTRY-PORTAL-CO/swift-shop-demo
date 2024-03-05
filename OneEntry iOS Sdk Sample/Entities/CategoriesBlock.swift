//
//  CategoriesBlock.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 05.03.2024.
//

import Foundation
import OneEntry

struct CategoriesBlock {
    var title: String
    var pageURL: String
}

extension CategoriesBlock {
    init?(from block: OneEntryBlock) {
        guard let title = block.localizeInfo(languageCode: "en_US")?.title,
              let page = block.localizeAttribute("page", languageCode: "en_US")?.stringValue
        else { return nil }
        
        self.title = title
        self.pageURL = page
    }
}
