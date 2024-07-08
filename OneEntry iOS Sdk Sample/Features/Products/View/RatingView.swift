//
//  StarsRating.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 29.03.2024.
//

import SwiftUI

struct RatingView: View {
    var rate: CGFloat
    var max: Int
    
    init(rate: CGFloat, max: Int) {
        self.rate = rate
        self.max = max
    }
    
    init(rate: CGFloat) {
        self.rate = rate
        self.max = Int(rate)
    }
    
    var body: some View {
        HStack {
            ForEach(0..<max, id: \.self) { i in
                Image(systemName: "star")
                    .resizable()
                    .scaledToFit()
                    .overlay {
                        let index = rate - CGFloat(i)
                        let progress = index > 1 ? 1 : index
                        
                        Star(progress: progress)
                    }
            }
        }
    }
    
    @ViewBuilder
    private func Star(progress: CGFloat) -> some View {
        Image(systemName: "star.fill")
            .resizable()
            .scaledToFit()
            .mask {
                GeometryReader { geometry in
                    let width = geometry.size.width
                    
                    Rectangle()
                        .frame(width: progress <= 0 ? 0 : width * progress)
                }
            }
    }
}

#Preview("Constant max", traits: .sizeThatFitsLayout) {
    Group {
        ForEach(0...5, id: \.self) { _ in
            RatingView(rate: .random(in: 2...5), max: 5)
                .frame(maxHeight: 50)
                .foregroundStyle(.green)
        }
    }
}

#Preview("Auto max", traits: .sizeThatFitsLayout) {
    Group {
        ForEach(0...5, id: \.self) { _ in
            RatingView(rate: .random(in: 2...5))
                .frame(maxHeight: 50)
                .foregroundStyle(.green)
        }
    }
}

#Preview("Invalidate", traits: .sizeThatFitsLayout) {
    RatingView(rate: 5, max: 4)
        .frame(maxHeight: 50)
        .foregroundStyle(.green)
}
