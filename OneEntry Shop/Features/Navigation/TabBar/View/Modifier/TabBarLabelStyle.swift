//
//  StackLabelStyle.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 9/2/24.
//

import SwiftUI

extension LabelStyle where Self == TabBarLabelStyle {
    static var bar: Self { .init() }
}

struct TabBarLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        VStack(spacing: 7) {
            configuration.icon
                .font(.title3)
                .fontWeight(.medium)
                .frame(width: 25, height: 25)
            
            configuration.title
                .font(.caption2)
                .fontWeight(.medium)
        }
    }
}

extension TabBarLabelStyle {
    enum Stack {
        case vertical, horizontal
    }
}

#Preview {
    Label("Title", systemImage: "globe")
        .labelStyle(.bar)
}
