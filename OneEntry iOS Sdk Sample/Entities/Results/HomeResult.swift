//
//  HomeResult.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import Foundation

struct HomeResult {
    var recent: [RecentBlock]
    var categories: [CategoriesBlock]
    var content: [ContentBlock]
}

extension HomeResult {
    static let preview = HomeResult(
        recent: [
            .bestSeller
        ],
        categories: [
            .planets,
            .set,
            .shipDesigner,
            .softToy
        ],
        content: [
            .bestSeller
        ]
    )
}
