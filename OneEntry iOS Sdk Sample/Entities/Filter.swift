//
//  Filter.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 08.05.2024.
//

import Foundation

struct Filter: Equatable {
    var price: Price? = nil
    var sticker: Sticker? = nil
    var color: ProductColor? = nil
}

extension Filter {
    struct Price: Equatable {
        var min: Double
        var max: Double
    }
}
