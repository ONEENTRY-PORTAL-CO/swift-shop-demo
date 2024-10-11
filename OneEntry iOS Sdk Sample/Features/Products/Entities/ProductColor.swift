//
//  ProductColor.swift
//  OneEntry Sdk Sample
//
//  Created by Archibbald on 29.01.2024.
//  Copyright © 2024 OneEntry. All rights reserved.
//

import Foundation
import SwiftUI
import OneEntry

struct ProductColor: Identifiable, Hashable, Sendable {
    var id: String { title }
    var title: String
    var value: String
    var color: Color
}

extension ProductColor {
    init?(from list: OneEntryList) {
        let hex = list.extended?.stringValue
        
        guard let hex else { return nil }
        
        self.title = list.title
        self.value = list.value
        self.color = .init(hex: hex)
    }
    
    static let red = ProductColor(title: "Red", value: "red", color: .red)
    static let blue = ProductColor(title: "Blue", value: "blue", color: .blue)
    static let purple = ProductColor(title: "Purple", value: "purple", color: .purple)
    static let yellow = ProductColor(title: "Yellow", value: "yellow", color: .yellow)
    static let green = ProductColor(title: "Green", value: "green", color: .green)
    static let brown = ProductColor(title: "Brown", value: "brown", color: .brown)
    static let orange = ProductColor(title: "Orange", value: "orange", color: .orange)
    static let gray = ProductColor(title: "Gray", value: "gray", color: .gray)
    static let black = ProductColor(title: "Black", value: "black", color: .black)
    static let white = ProductColor(title: "White", value: "white", color: .white)
    static let allCases: [ProductColor] = [
        .red,
        .yellow,
        .blue,
        .purple,
        .green,
        .brown,
        .orange,
        .gray,
        .black,
        .white
    ]
}
