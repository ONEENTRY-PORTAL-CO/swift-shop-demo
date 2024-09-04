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
                .font(.system(size: 18, weight: .medium))
            
            configuration.title
                .font(.system(size: 10, weight: .medium))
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
