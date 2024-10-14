//
//  FavoritesView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 08.03.2024.
//

import SwiftUI
import SwiftData

struct Favorites: View {
    @Query var favorites: [Favorite]
    
    @EnvironmentObject var appModel: AppViewModel
    @EnvironmentObject var orderModel: OrderViewModel
    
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
                        ProductView(product)
                            .onCartChange { _ in
                                orderModel.addProduct(.init(product), notification: true)
                            }
                            .productStyle(.favorite)
                        
                        Divider()
                    }
                    .transitionScrolling()
                }
                .padding()
            }
        } else {
            Text("You don't have a favorite products 💔")
        }
    }
}

#Preview {
    Favorites()
        .adjustModelContainer()
}
