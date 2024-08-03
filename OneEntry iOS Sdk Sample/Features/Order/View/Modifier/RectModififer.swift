//
//  RectModififer.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 8/3/24.
//

import SwiftUI

fileprivate struct RectPreference: PreferenceKey {
    static let defaultValue: CGRect = .zero
    
    static func reduce(value: inout CGRect, nextValue: () -> CGRect) {
        value = nextValue()
    }
}

extension View {
    func rect(
        _ space: CoordinateSpace = .global,
        perform: @escaping (CGRect) -> Void
    ) -> some View {
        self
            .background {
                GeometryReader { geometry in
                    Color.clear
                        .preference(key: RectPreference.self, value: geometry.frame(in: space))
                        .onPreferenceChange(RectPreference.self, perform: perform)
                }
            }
    }
}
