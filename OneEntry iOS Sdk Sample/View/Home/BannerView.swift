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
        WebImage(url: block.image)
            .resizable()            
            .placeholder {
                GeometryReader { geometry in
                    let size = geometry.size
                    
                    Rectangle()
                        .fill(.regularMaterial)
                        .frame(width: size.width, height: size.height / 2)
                        .frame(maxHeight: .infinity)
                }
            }
            .scaledToFit()
            .frame(maxWidth: .infinity)
    }
}

#Preview("Banner") {
    BannerView(block: .bestSeller)
        .padding()
}
