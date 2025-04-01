//
//  Placeholders.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 31.07.2024.
//

import SwiftUI
import Shimmer

public extension View where Self == AnyView {
    @ViewBuilder
    static var shimmeringCircle: Self {
        AnyView(
            Circle()
                .fill(Color(uiColor: .systemGray5))
                .shimmering()
        )
    }
    
    @ViewBuilder
    static var shimmeringRectangle: Self {
        AnyView(
            RoundedRectangle(cornerRadius: 5)
                .fill(Color(uiColor: .systemGray5))
                .shimmering()
        )
    }
}

#Preview {    
    AnyView.shimmeringCircle
    AnyView.shimmeringRectangle
}
