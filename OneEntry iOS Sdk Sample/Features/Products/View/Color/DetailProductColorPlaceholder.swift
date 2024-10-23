//
//  DetailProductColorPlaceholder.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 10/23/24.
//

import SwiftUI
import Shimmer

extension DetailProduct.ColorsContainerView {
    struct Placeholder: View {
        var body: some View {
            HStack {
                Circle()
                    .fill(Color(.systemGray5))
                    .frame(width: 25, height: 25)
                    .padding(3)
                
                Text("Multi")
                    .font(.footnote)
                    .foregroundStyle(.primary)
                    .redacted(reason: .placeholder)
            }
            .shimmering()
        }
    }
}

#Preview("Color Placeholder", traits: .sizeThatFitsLayout) {
    DetailProduct.ColorsContainerView.Placeholder()
        .padding()
}
