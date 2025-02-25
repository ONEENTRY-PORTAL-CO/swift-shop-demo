//
//  Sort.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 03.05.2024.
//

import Foundation

@preconcurrency import OneEntryShared

struct Sort: Hashable, Sendable {
    var key: String
    var direction: OneEntryShared.SortOrder
}

extension Sort {
    static let priceASC = Sort(key: "price", direction: .asc)
    static let priceDESC = Sort(key: "price", direction: .desc)
}
