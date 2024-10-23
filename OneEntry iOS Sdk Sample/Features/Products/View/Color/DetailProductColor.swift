//
//  DetailProductColor.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 10/23/24.
//

import SwiftUI

extension DetailProduct {
    struct ColorsContainerView: View {
        var colors: [ProductColor]
        
        var columns: [GridItem] = .init(
            repeating: .init(
                .fixed(25),
                spacing: -7,
                alignment: .center
            ),
            count: 2
        )
        
        var body: some View {
            HStack {
                HStack(spacing: -16) {
                    ForEach(colors) { color in
                        Circle()
                            .fill(color.color)
                            .frame(width: 25, height: 25)
                            .padding(3)
                    }
                }
                .overlay {
                    Capsule()
                        .stroke(.secondary)
                }
                
                Group {
                    if colors.count == 1 {
                        Text(colors[0].title)
                    } else if !colors.isEmpty {
                        Text("Multi")
                    }
                }
                .font(.footnote)
                .foregroundStyle(.primary)
            }
        }
    }
}

#Preview("Colors", traits: .sizeThatFitsLayout) {
    Group {
        DetailProduct.ColorsContainerView(colors: [.red, .green, .blue])
            .foregroundStyle(.gray, .clear)
        
        DetailProduct.ColorsContainerView(colors: [.red, .green, .blue])
            .foregroundStyle(.accent, .accent)
        
        DetailProduct.ColorsContainerView(colors: [.purple])
            .foregroundStyle(.gray, .clear)
        
        DetailProduct.ColorsContainerView(colors: [.purple])
            .foregroundStyle(.accent, .accent)
    }
    .padding()
}
