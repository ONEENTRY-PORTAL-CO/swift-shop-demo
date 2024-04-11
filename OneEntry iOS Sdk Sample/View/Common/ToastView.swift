//
//  ToastView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 09.04.2024.
//

import SwiftUI

struct ToastView: View {
    var title: String
    var image: Image
    var tint: Color
    
    var body: some View {
        VStack(spacing: 15) {
            tint
                .padding([.top, .horizontal], -16)
                .frame(height: 0)
            
            HStack(spacing: 25) {
                image
                    .resizable()
                    .fontWeight(.bold)
                    .scaledToFit()
                    .frame(width: 30)
                    .foregroundStyle(tint)
                
                Text(title)
            }
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .shadow(color: .primary.opacity(0.4), radius: 4)
    }
}

extension ToastView {
    @ViewBuilder
    static func failure(_ message: String) -> ToastView {
        ToastView(title: message, image: .init(systemName: "exclamationmark.triangle.fill"), tint: .red)
    }
    
    @ViewBuilder
    static func warning(_ message: String) -> ToastView {
        ToastView(title: message, image: .init(systemName: "exclamationmark.triangle.fill"), tint: .yellow)
    }
}

#Preview("Default group", traits: .sizeThatFitsLayout) {
    Group {
        ToastView.failure("Oops! We got some problems with our servers! It's not your fault. Please try to reload in some minutes.")
        
        ToastView.warning("No products were found for this request 😥")
    }
    .padding()
}
