//
//  RecentProductView.swift
//  OneEntry Sdk Sample
//
//  Created by Archibbald on 20.01.2024.
//  Copyright © 2024 OneEntry. All rights reserved.
//

import SwiftUI
import SDWebImageSwiftUI
import OneEntry

struct RecentProductView: View {
    var block: RecentBlock
    
    var body: some View {
        ZStack {
            AsyncImageView(url: block.background)
                .placeholder {
                    Rectangle()
                        .fill(Color(uiColor: .systemGray5))
                        .frame(width: 250, height: 600)
                }
                .scaledToFit()
            
            AsyncImageView(url: block.content)
                .placeholder(.shimmeringCircle)
                .padding()
        }
        .frame(maxWidth: 185, maxHeight: 260)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(alignment: .bottom) {
            Text(block.title)
                .fontWeight(.bold)
                .foregroundStyle(.white)
                .padding()
        }
        .overlay(alignment: .topLeading) {
            WebImage(url: block.sticker?.icon)
                .resizable()
                .scaledToFit()
                .frame(width: 40, height: 40)
                .padding()
        }
    }
}

#Preview("Product View", traits: .sizeThatFitsLayout) {
    RecentProductView(block: .bestSeller)
}
