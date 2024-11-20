//
//  CartProductViewStyle.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 10/18/24.
//

import SwiftUI
import OneEntry

extension ProductViewStyle where Self == CartProductViewStyle {
    static func cart(quantity: Int) -> Self { .init(quantity: quantity) }
}

struct CartProductViewStyle: ProductViewStyle {
    var quantity: Int
    
    func body(configuration: Configuration) -> some View {
        CartProductView(
            product: AnyProduct(configuration.product),
            quantity: quantity,
            minus: { configuration.cartAction(.remove) },
            plus: { configuration.cartAction(.add) },
            trash: { configuration.cartAction(.removeAll) }
        )
    }
}

fileprivate struct CartProductView: View {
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

#Preview("Cart product view", traits: .sizeThatFitsLayout) {
    @Previewable @State var catsQuantity = 0
    @Previewable @State var ninjaQuantity = 0
    
    VStack(spacing: 10) {
        ProductView(AnyProduct.cat)
            .onCartChange { action in
                switch action {
                    case .add: catsQuantity += 1
                    case .remove: catsQuantity -= 1
                    case .removeAll: catsQuantity = 0
                }
            }
            .productStyle(.cart(quantity: catsQuantity))
        
        ProductView(AnyProduct.ninja)
            .onCartChange { action in
                switch action {
                    case .add: ninjaQuantity += 1
                    case .remove: ninjaQuantity -= 1
                    case .removeAll: ninjaQuantity = 0
                }
            }
            .productStyle(.cart(quantity: ninjaQuantity))
    }
    .padding()
}

