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
                    ForEach(favorites) { product in
                        ProductView(product: product, style: .favorites)
                        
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
