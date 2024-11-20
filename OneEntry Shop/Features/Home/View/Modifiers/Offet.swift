//
//  Offet.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 11.04.2024.
//

import SwiftUI

extension View {
    @ViewBuilder
    func offset(
        _ space: CoordinateSpace,
        perform: @escaping (CGRect) -> Void
    ) -> some View {
        self
            .background {
                GeometryReader { geometry in
                    Color.clear
                        .onChange(of: geometry.frame(in: space)) { oldValue, rect in
                            perform(rect)
                        }
                }
            }
    }
}
