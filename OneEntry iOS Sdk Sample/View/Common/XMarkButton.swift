//
//  XMarkButton.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 08.04.2024.
//

import SwiftUI

struct XMarkButton: View {
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark.circle.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 30, height: 30)
                .foregroundStyle(.gray, Color(.systemGray4).opacity(0.6))
        }
    }
}

#Preview("XMark", traits: .sizeThatFitsLayout) {
    XMarkButton { }
        .padding()
}
