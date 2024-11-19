//
//  FavoritesView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 08.03.2024.
//

import SwiftUI
import SwiftData

struct Favorites: View {
    @EnvironmentObject var favoriteModel: FavoriteViewModel
    @EnvironmentObject var appModel: AppViewModel
    @EnvironmentObject var orderModel: OrderViewModel
    
    var favorites: [AnyProduct] {
        Array(favoriteModel.favorites)
    }
    
    var body: some View {
        NavigationStack {
            Content()
                .navigationTitle("Favorites")
                .animation(.default, value: favorites)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            appModel.sideBarActive.toggle()
                        } label: {
                            Image(systemName: "sidebar.left")
                        }
                    }
                }
                .tabBarInsets()
        }
    }
    
    @ViewBuilder
    private func Content() -> some View {
        if !favorites.isEmpty {
            ScrollView {
                VStack {
                    ForEach(favorites.sorted(by: { $0.id < $1.id })) { product in
                        let contains = favoriteModel.contains(product)
                        
                        ProductView(product)
                            .favorite(contains)
                            .onCartChange { _ in
                                if product.status == .available {
                                    UserViewModel.subscribe(to: product)
                                    orderModel.addProduct(product, notification: true)
                                }
                            }
                            .onFavoriteChange {
                                if contains {
                                    if orderModel.cart[product] == 0 {
                                        UserViewModel.unsubscribe(from: product)
                                    }
                                    FavoriteViewModel.remove(favorite: product)
                                } else {
                                    UserViewModel.subscribe(to: product)
                                    FavoriteViewModel.insert(favorite: product)
                                }
                            }
                            .productStyle(.favorite)
                        
                        Divider()
                    }
                    .transitionScrolling()
                }
                .padding()
            }
            .refreshable {
                await favoriteModel.fetch(replace: true)
            }
        } else {
            Text("You don't have a favorite products 💔")
        }
    }
}

#Preview {
    Favorites()
}
