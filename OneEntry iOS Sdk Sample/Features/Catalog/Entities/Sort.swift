//
//  Sort.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 03.05.2024.
//

import Foundation
import OneEntry

struct Sort: Equatable, Sendable {
    var key: String
    var direction: SortDirection
}

extension Sort {
    static let priceASC = Sort(key: "price", direction: .asc)
    static let priceDESC = Sort(key: "price", direction: .desk)
}
