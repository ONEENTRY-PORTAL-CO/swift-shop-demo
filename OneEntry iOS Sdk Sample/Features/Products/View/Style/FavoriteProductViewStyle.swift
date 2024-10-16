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
    @State var product: AnyProduct
    var configuration: ProductViewStyle.Configuration
    
    var body: some View {
        HStack {
            AsyncImageView(url: product.image)
                .placeholder(.shimmeringCircle)
                .scaledToFit()
                .padding()
                .background(Color(uiColor: .systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            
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
                        configuration.cartAction(product)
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
        .onReceive(
            NotificationCenter.default
                .publisher(for: UserViewModel.productDidChanged)
                .compactMap { $0.object as? (id: Int, price: Double?, status: ProductNotification.Product.Status) }
                .filter { $0.id == product.id }
        ) { notification in
            let identifier = notification.status.identifier
            let title = notification.status.info.title
            
            if let price = notification.price {
                product.price = price
            }
            
            if let title {
                product.status = .init(id: identifier, title: title)
            }
        }
    }
}
