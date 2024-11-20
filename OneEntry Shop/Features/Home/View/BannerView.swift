//
//  BannerView.swift
//  OneEntry Sdk Sample
//
//  Created by Archibbald on 22.01.2024.
//  Copyright © 2024 OneEntry. All rights reserved.
//

import SwiftUI
import SDWebImageSwiftUI

struct BannerView: View {
    let block: ContentBlock
    
    var body: some View {
        AsyncImageView(url: block.image)
            .placeholder(.shimmeringRectangle)
            .scaledToFit()
            .frame(maxWidth: .infinity)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay(alignment: .bottomLeading) {
                Text(block.title)
                    .font(.title)
                    .padding()
                    .foregroundStyle(.white)
            }
    }
}

#Preview("Banner") {
    BannerView(block: .bestSeller)
        .padding()
}
