//
//  CartProduct.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 31.07.2024.
//

import SwiftUI
import SDWebImageSwiftUI

extension CartView {
    struct ProductView: View {
        var product: AnyProduct
        var quantity: Int
        var minus: () -> Void
        var plus: () -> Void
        var trash: () -> Void
        
        var body: some View {
            HStack {
                AsyncImageView(url: product.image)
                    .placeholder(.shimmeringCircle)
                    .padding(10)
                    .frame(maxWidth: 70)
                    .background(.regularMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 5))
                
                Content()
                    .padding(.vertical, 5)
                
                Spacer()
                
                CartButtons()
            }
            .frame(height: 60)
        }
        
        @ViewBuilder
        private func Content() -> some View {
            VStack(alignment: .leading) {
                Text(product.title)
                    .font(.subheadline)
                    .opacity(0.8)
                
                Spacer()
                
                Text("$ \(product.price, specifier: "%.0f")")
                    .bold()
            }
        }
        
        @ViewBuilder
        private func CartButtons() -> some View {
            HStack(spacing: 30) {
                HStack(spacing: 15) {
                    Button("-", action: minus)
                        .font(.system(size: 18))
                        .tint(.primary)
                    
                    Text(verbatim: "\(quantity)")
                        .font(.callout)
                        .fontWeight(.semibold)
                        .contentTransition(.numericText(value: Double(quantity)))
                        .animation(.default, value: quantity)
                    
                    Button("+", action: plus)
                        .font(.system(size: 18))
                        .tint(.primary)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 3)
                .background(.regularMaterial, in: Capsule())
                .fixedSize()
                
                Button(action: trash) {
                    Image(systemName: "trash")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 18, height: 18)
                }
                .tint(.primary)
            }
            .frame(maxHeight: .infinity, alignment: .bottom)
        }
    }
}

#Preview("Cart product view", traits: .sizeThatFitsLayout) {
    @Previewable @State var catsQuantity = 0
    @Previewable @State var ninjaQuantity = 0
    
    VStack(spacing: 10) {
        CartView.ProductView(product: .cat, quantity: catsQuantity) {
            catsQuantity -= 1
        } plus: {
            catsQuantity += 1
        } trash: {
            catsQuantity = 0
        }
        
        CartView.ProductView(product: .ninja, quantity: ninjaQuantity) {
            ninjaQuantity -= 1
        } plus: {
            ninjaQuantity += 1
        } trash: {
            ninjaQuantity = 0
        }
    }
    .padding()
}
