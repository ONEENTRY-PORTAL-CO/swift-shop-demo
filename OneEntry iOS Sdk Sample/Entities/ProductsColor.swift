//
//  ProductColor.swift
//  OneEntry Sdk Sample
//
//  Created by Archibbald on 29.01.2024.
//  Copyright © 2024 OneEntry. All rights reserved.
//

import Foundation
import SwiftUI

enum ProductsColor: String, CaseIterable, Identifiable, Encodable {
    case black
    case red
    case gray
    case blue
    case navy
    case green
    case yellow
    case pink
    case purple
    case orange
    
    var id: Self { self }
    
    var description: String {
        rawValue.capitalized
    }
    
    var color: Color {
        switch self {
            case .black: return .black
            case .red: return .red
            case .gray: return .gray
            case .blue: return .blue
            case .navy: return .indigo
            case .green: return .green
            case .yellow: return .yellow
            case .pink: return .pink
            case .purple: return .purple
            case .orange: return .orange
        }
    }
}
