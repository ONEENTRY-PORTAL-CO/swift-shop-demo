//
//  ProductView.swift
//  OneEntry Sdk Sample
//
//  Created by Archibbald on 24.01.2024.
//  Copyright © 2024 OneEntry. All rights reserved.
//

import SwiftUI
import SDWebImageSwiftUI
import SwiftData
import Shimmer

struct ProductView: View {
    var product: any ProductType
    var style: Style = .catalog
    
    @State private var imagePlaceholder = true
    @State private var stickerPlaceholder = true
    
    @Query var favorites: [Favorite]
    @Environment(\.modelContext) var context
    @Environment(\.colorScheme) var scheme
            
    enum Style {
        case catalog, favorites, cart, order
    }
    
    var body: some View {
        switch style {
            case .catalog:
                CompactProduct()
            case .favorites, .cart, .order:
                MediumProduct()
        }
    }
    
    @ViewBuilder
    func CompactProduct() -> some View {
        VStack {
            WebImage(url: product.image)
                .resizable()
                .onSuccess {_,_,_ in
                    withAnimation {
                        imagePlaceholder = false
                    }
                }
                .overlay {
                    if imagePlaceholder {
                        Circle()
                            .fill(Color(uiColor: .systemGray5))
                            .shimmering()
                    }
                }
                .scaledToFit()
            
            Spacer()
            
            Text(product.title)
            
            Text("$ \(product.price, specifier: "%.0f")")
                .fontWeight(.medium)
            
            let status = product.status
            let statusColor: Color = status == .unavailable ? .gray : .accent
            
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
            WebImage(url: product.sticker?.icon)
                .resizable()
                .onSuccess { _, _, _ in
                    withAnimation {
                        stickerPlaceholder = false
                    }
                }
                .overlay {
                    if stickerPlaceholder {
                        Circle()
                            .fill(Color(.systemGray5))
                            .shimmering()
                    }
                }
                .scaledToFit()
                .frame(maxWidth: 30, maxHeight: 30)
                .padding()
        }
    }
    
    @ViewBuilder
    private func MediumProduct() -> some View {
        HStack {
            WebImage(url: product.image)
                .resizable()
                .onSuccess {_,_,_ in 
                    withAnimation {
                        imagePlaceholder = false
                    }
                }
                .overlay {
                    if imagePlaceholder {
                        Circle()
                            .fill(Color(uiColor: .systemGray5))
                            .shimmering()
                    }
                }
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
                        
                    } label: {
                        Image(systemName: "basket")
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
                if let model {
                    context.delete(model)
                    try? context.save()
                }
            } else {
                let entity = Favorite(from: product)
                context.insert(entity)
                try? context.save()
            }
        }
    }
}

#Preview("Catalog product", traits: .sizeThatFitsLayout) {
    ProductView(product: Product.cat)
        .adjustModelContainer()
}

#Preview("Favorite product", traits: .sizeThatFitsLayout) {
    ProductView(product: Product.cat, style: .favorites)
        .adjustModelContainer()
}
