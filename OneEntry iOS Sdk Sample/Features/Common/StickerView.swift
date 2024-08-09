//
//  StickerView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 08.05.2024.
//

import SwiftUI
import SDWebImageSwiftUI
import Shimmer

struct StickerView: View {
    var sticker: Sticker
    var selected: Bool = false
    
    var body: some View {
        HStack {
            // TODO: Исправить на AsyncImageView
            AsyncImageView(url: sticker.icon)
                .placeholder(.shimmeringCircle)
                .frame(width: 25, height: 25)
                .padding(3)
                .overlay {
                    Circle()
                        .strokeBorder(selected ? .accent : .clear)
                }
            
            Text(sticker.title)
                .font(.caption)
                .foregroundStyle(selected ? .accent : .gray)
        }
    }
}

#Preview("Unselected", traits: .sizeThatFitsLayout) {
    StickerView(sticker: .bestSeller)
        .padding()
}

#Preview("Selected", traits: .sizeThatFitsLayout) {
    StickerView(sticker: .bestSeller, selected: true)
        .padding()
}

