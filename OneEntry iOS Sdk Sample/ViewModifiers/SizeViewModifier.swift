//
//  SizeViewModifier.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 18.03.2024.
//

import SwiftUI

fileprivate struct Size: PreferenceKey {
    static var defaultValue: CGSize = .zero
    
    static func reduce(value: inout Value, nextValue: () -> Value) {
        value = nextValue()
    }
}

extension View {
    func size(perform: @escaping (CGSize) -> Void) -> some View {
        self
            .background {
                GeometryReader { geometry in
                    Color.clear
                        .preference(key: Size.self, value: geometry.size)
                        .onPreferenceChange(Size.self, perform: perform)
                }
            }
    }
}
