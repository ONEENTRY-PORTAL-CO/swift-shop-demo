//
//  TabBarPaddings.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 9/4/24.
//

import SwiftUI

extension View {
    @ViewBuilder
    func tabBarInsets() -> some View {
        self
            .modifier(TabBarPaddingModifier())
    }
}

fileprivate struct TabBarPaddingModifier: ViewModifier {
    @Environment(\.tabBarSize) var size
    
    func body(content: Content) -> some View {
        content
            .safeAreaPadding(.bottom, size.height)
    }
}

#Preview {
    Text("Hello, world!")
        .tabBarInsets()
}
