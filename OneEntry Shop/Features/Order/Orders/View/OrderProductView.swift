//
//  OrderProductView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 8/21/24.
//

import SwiftUI

extension DetailOrderView {
    struct ProductView: View {
        var product: Order.Product
        
        var body: some View {
            HStack(spacing: 20) {
                AsyncImageView(url: product.image)
                    .aspectRatio(0.8, contentMode: .fit)
                    .frame(maxHeight: .infinity)
                    .padding(8)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 10))
                
                ProductContent()
                
                Spacer()
            }
            .frame(height: 110)
        }
        
        @ViewBuilder
        private func ProductContent() -> some View {
            VStack(alignment: .leading, spacing: 7) {
                Text(product.title)
                
                Text("$ \(product.price, specifier: "%.0f")")
                
                Text("**Quantity:** \(product.quantity)")
                
                Text("**Amount:** $ \(product.price * Double(product.quantity), specifier: "%.0f")")
            }
            .font(.subheadline)
        }
    }
}

#if DEBUG
#Preview("Product", traits: .sizeThatFitsLayout) {
    DetailOrderView.ProductView(product: .ninja)
        .padding()
}
#endif
