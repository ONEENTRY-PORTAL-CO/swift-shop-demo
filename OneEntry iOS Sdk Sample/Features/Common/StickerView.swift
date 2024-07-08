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
    
    @State private var placeholder = true
    
    var body: some View {
        HStack {
            WebImage(url: sticker.icon)
                .resizable()
                .onSuccess { _, _, _ in
                    withAnimation {
                        placeholder = false
                    }
                }
                .scaledToFit()
                .frame(width: 25, height: 25)
                .overlay {
                    if placeholder {
                        Circle()
                            .fill(Color(.systemGray4))
                            .shimmering()
                    }
                }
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

