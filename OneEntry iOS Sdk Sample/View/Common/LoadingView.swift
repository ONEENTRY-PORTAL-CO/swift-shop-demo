//
//  LoadingView.swift
//  OneEntry Sdk Sample
//
//  Created by Archibbald on 01.02.2024.
//  Copyright © 2024 OneEntry. All rights reserved.
//

import SwiftUI

struct LoadingView: View {
    @State var animate = false
    
    var body: some View {
        let side: CGFloat = animate ? 120 : 100
        
        Image("logo.small")
            .resizable()
            .scaledToFit()
            .frame(maxWidth: side, maxHeight: side)
            .onAppear {
                withAnimation(
                        .easeInOut
                        .speed(0.13)
                        .repeatForever()
                ) {
                    animate = true
                }
            }
    }
}

#Preview {
    LoadingView()
}
