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
    var selection: Color? = nil
    
    var body: some View {
        if let color {
            HStack {
                
//                color.color
//                    .frame(width: 30, height: 30)
//                    .clipShape(Circle())
                
                Circle()
                    .fill(Color(uiColor: .systemGray5))
                    .frame(width: 30, height: 30)
                    .overlay {
                        Circle()
                            .strokeBorder(selection ?? .clear)
                    }
                    .shimmering()
                
                Text(color.title)
                    .font(.caption)
                    .foregroundStyle(selection ?? .gray)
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
    ProductColorView(color: .init(title: "orange", hex: "#EC722B"))
}

#Preview("Loading", traits: .sizeThatFitsLayout) {
    ProductColorView()
}
