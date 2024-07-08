//
//  ProductColorView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 01.04.2024.
//

import SwiftUI
import Shimmer

struct ProductColorView: View {
    var color: ProductColor? = nil
    var selected: Bool = false
    
    var body: some View {
        if let color {
            HStack {
                color.color
                    .frame(width: 30, height: 30)
                    .clipShape(Circle())
                    .padding(3)
                    .overlay {
                        Circle()
                            .strokeBorder(selected ? .accent : .clear)
                    }
                
                Text(color.value)
                    .font(.caption)
                    .foregroundStyle(selected ? .accent : .gray)
            }
        } else {
            HStack {
                Circle()
                    .fill(Color(uiColor: .systemGray5))
                    .frame(width: 30, height: 30)
                
                Text("Title")
                    .font(.caption)
                    .foregroundStyle(.gray)
                    
            }
            .redacted(reason: .placeholder)
            .shimmering()
        }
    }
}

#Preview("Success", traits: .sizeThatFitsLayout) {
    Group {
        ProductColorView(color: .blue)
        ProductColorView(color: .blue, selected: true)
    }
    .padding()
}

#Preview("Loading", traits: .sizeThatFitsLayout) {
    Group {
        ProductColorView()
        ProductColorView(selected: true)
    }
    .padding()
}
