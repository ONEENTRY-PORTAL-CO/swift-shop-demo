//
//  HomeResult.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import Foundation

struct ContentResult {
    var recent: [RecentBlock]
    var categories: [Category]
    var content: [ContentBlock]
}

extension ContentResult {
    static let preview = ContentResult(
        recent: [
            .bestSeller
        ],
        categories: [
            .planets,
            .set            
        ],
        content: [
            .bestSeller
        ]
    )
}
