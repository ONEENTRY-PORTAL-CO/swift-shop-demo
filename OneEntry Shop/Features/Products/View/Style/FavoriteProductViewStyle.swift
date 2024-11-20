//
//  FavoriteProductViewStyle.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 10/14/24.
//

import SwiftUI
import OneEntry

extension ProductViewStyle where Self == FavoriteProductViewStyle {
    static var favorite: Self { .init() }
}

struct FavoriteProductViewStyle: ProductViewStyle {
    func body(configuration: Configuration) -> some View {
        FavoriteProductView(
            product: .init(configuration.product),
            configuration: configuration
        )
    }
}

fileprivate struct FavoriteProductView: View {
    var product: AnyProduct
    var configuration: ProductViewStyle.Configuration
    
    var body: some View {
        HStack {
            AsyncImageView(url: product.image)
                .placeholder(.shimmeringCircle)
                .scaledToFit()
                .padding()
                .background(Color(uiColor: .systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .frame(maxWidth: 110)
                .layoutPriority(2)
            
            Group {
                VStack(alignment: .leading) {
                    Text(product.title)
                    
                    Spacer()
                    
                    Text("$ \(product.price, specifier: "%.0f")")
                        .fontWeight(.medium)
                        .contentTransition(.numericText(value: product.price))
                        .animation(.default, value: product.price)
                }
                
                Spacer()
                
                VStack {
                    Button(action: configuration.favoriteAction) {
                        Image(systemName: "trash")
                    }
                    .tint(.primary)
                    
                    Spacer()
                    
                    Button {
                        configuration.cartAction(.add)
                    } label: {
                        Image(systemName: product.status == .available ? "basket" : "bell.badge")
                            .contentTransition(.symbolEffect(.replace))
                            .animation(.default, value: product.status)
                    }
                }
            }
            .padding(.vertical)
        }
        .aspectRatio(2.5/1, contentMode: .fit)
    }
}
