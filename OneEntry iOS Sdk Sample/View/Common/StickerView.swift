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
            
            Text(sticker.title)
                .font(.caption)
                .foregroundStyle(.gray)
        }
    }
}

#Preview {
    StickerView(sticker: .bestSeller)
}
