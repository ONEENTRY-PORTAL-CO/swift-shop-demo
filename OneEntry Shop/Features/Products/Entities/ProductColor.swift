//
//  ProductColor.swift
//  OneEntry Sdk Sample
//
//  Created by Archibbald on 29.01.2024.
//  Copyright © 2024 OneEntry. All rights reserved.
//

import Foundation
import SwiftUI

import OneEntryShared

struct ProductColor: Identifiable, Hashable, Sendable {
    var id: String { title }
    var title: String
    var value: String
    var hex: String
    var color: Color { .init(hex: hex) }
}

extension ProductColor {
    init?(from list: ListRow) {
        let hex = try? list.extended?.valueAsString()
        
        guard let hex else { return nil }
        
        self.title = list.title
        self.value = list.value
        self.hex = hex
    }
    
    static let red = ProductColor(title: "Red", value: "red", hex: "#FF5267")
    static let blue = ProductColor(title: "Blue", value: "blue", hex: "#4292FFFE")
    static let purple = ProductColor(title: "Purple", value: "purple", hex: "#702DC6")
    static let yellow = ProductColor(title: "Yellow", value: "yellow", hex: "#FFE100")
    static let green = ProductColor(title: "Green", value: "green", hex: "#34FD48")
    static let allCases: [ProductColor] = [
        .red,
        .yellow,
        .blue,
        .purple,
        .green,
    ]
}
