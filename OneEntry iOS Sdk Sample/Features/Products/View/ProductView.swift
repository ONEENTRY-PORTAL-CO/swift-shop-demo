//
//  ProductView.swift
//  OneEntry Sdk Sample
//
//  Created by Archibbald on 24.01.2024.
//  Copyright © 2024 OneEntry. All rights reserved.
//

import SwiftUI
import OneEntry
import SDWebImageSwiftUI
import SwiftData
import Shimmer

struct ProductView: View {
    typealias CartAction = (_ product: AnyProduct) -> Void
    
    @State var product: any ProductType
    var style: Style = .catalog
    var action: CartAction = { _ in }
    
    @Query var favorites: [Favorite]
    @Environment(\.modelContext) var context
    @Environment(\.colorScheme) var scheme
            
    enum Style {
        case catalog, favorites
    }
    
    var body: some View {
        switch style {
            case .catalog:
                CompactProduct()
            case .favorites:
                MediumProduct()
                    .onReceive(
                        NotificationCenter.default
                            .publisher(for: UserViewModel.productDidChanged)
                            .compactMap { $0.object as? (id: Int, price: Double?, status: ProductNotification.Product.Status) }
                            .filter { $0.id == product.id }
                    ) { object in
                        if let price = object.price {
                            product.price = price
                            model?.price = price
                        }
                        
                        if let title = object.status.info.title {
                            let status = ProductStatus(id: object.status.identifier, title: title)
                            
                            product.status = status
                            model?.status = status
                        }
                    }
        }
    }
    
    @ViewBuilder
    func CompactProduct() -> some View {
        VStack {
            AsyncImageView(url: product.image)
                .placeholder(.shimmeringCircle)
                .scaledToFit()
            
            Spacer()
            
            Text(product.title)
            
            Text("$ \(product.price, specifier: "%.0f")")
                .fontWeight(.medium)
            
            let status = product.status
            let condition = status == .unavailable
            let statusColor: Color = condition ? .gray : .accent
            
            Button {
                action(.init(product))
            } label: {
                Text(status.title.localized)
                    .font(.footnote)
                    .frame(maxWidth: .infinity)
                    .padding(5)
                    .clipShape(Capsule())
                    .background(
                        Capsule()
                            .stroke(statusColor, style: .init(lineWidth: 1))
                    )
                    .foregroundStyle(statusColor)
            }
            .disabled(product.status != .available)
        }
        .padding()
        .aspectRatio(1/1.5, contentMode: .fit)
        .frame(maxHeight: 270)
        .background(Color(uiColor: scheme == .dark ? .systemGray5 : .systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(alignment: .topTrailing) {
            Button(action: toggleFavorites) {
                Image(systemName: isFavorite ? "heart.fill" : "heart")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxWidth: 20, maxHeight: 20)
                    .padding()
            }
            .contentTransition(.symbolEffect(.replace))
            .foregroundStyle(.accent)
        }
        .overlay(alignment: .topLeading) {
            AsyncImageView(url: product.sticker?.icon)
                .placeholder(.shimmeringCircle)
                .scaledToFit()
                .frame(maxWidth: 30, maxHeight: 30)
                .padding()
        }
    }
    
    @ViewBuilder
    private func MediumProduct() -> some View {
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
                    if style == .favorites {
                        Button(action: toggleFavorites) {
                            Image(systemName: "trash")
                        }
                        .tint(.primary)
                    }
                    
                    Spacer()
                    
                    Button {
                        action(AnyProduct(product))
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
    
    // MARK: - Favorites controll
    private var model: Favorite? {
        favorites.first(where: { $0.id == product.id })
    }
    
    private var isFavorite: Bool { model != nil }
    
    private func toggleFavorites() {
        withAnimation {
            if isFavorite {
                UserViewModel.unsubscribe(from: AnyProduct(product))
                
                if let model {
                    context.delete(model)
                    try? context.save()
                }
            } else {
                UserViewModel.subscribe(to: AnyProduct(product))
                
                let entity = Favorite(from: product)
                context.insert(entity)
                try? context.save()
            }
        }
    }
}

#Preview("Catalog product", traits: .sizeThatFitsLayout) {
    ProductView(product: AnyProduct.cat)
        .adjustModelContainer()
}

#Preview("Favorite product", traits: .sizeThatFitsLayout) {
    ProductView(product: AnyProduct.cat, style: .favorites)
        .adjustModelContainer()
}
