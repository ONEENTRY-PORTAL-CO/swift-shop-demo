//
//  SideLabelStyle.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 11/4/24.
//

import SwiftUI

extension LabelStyle where Self == SideLabelStyle {
    static var side: SideLabelStyle { .init() }
}

struct SideLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 15) {
            configuration.icon
                .frame(width: 25, height: 25, alignment: .leading)
            
            configuration.title
        }
    }
}
