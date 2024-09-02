//
//  AppNavigationView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import SwiftUI
import FetchingResult

struct AppNavigationView: View {
    typealias Destination = AppViewModel.AppScreen
    
    @State private var category: Category = .all
    @State private var filter: Filter? = nil
    
    @StateObject private var appModel = AppViewModel()
    @StateObject private var orderModel = OrderViewModel()
    
    @EnvironmentObject var fetchingModel: FetchingViewModel
    
    var body: some View {
        TabView(selection: $appModel.screen) {
            Home()
                .tag(AppViewModel.AppScreen.home)
                .toolbar(.hidden, for: .tabBar)
                .tabItem {
                    Label("Home", systemImage: "house")
                }
            
            Catalog()
                .tag(AppViewModel.AppScreen.catalog)
                .toolbar(.hidden, for: .tabBar)
                .tabItem {
                    Label("Catalog", systemImage: "square.grid.2x2.fill")
                }
            
            Favorites()
                .tag(AppViewModel.AppScreen.favorites)
                .toolbar(.hidden, for: .tabBar)
                .tabItem {
                    Label("Favorites", systemImage: "heart")
                }
            
            Cart()
                .tag(AppViewModel.AppScreen.cart)
                .toolbar(.hidden, for: .tabBar)
                .tabItem {
                    Label("Cart", systemImage: "cart")
                }
                .badge(orderModel.cart.quantity)
                .badgeColor(.accent)
            
            UserView()
                .tag(AppViewModel.AppScreen.settings)
                .tabItem {
                    Label("Profile", systemImage: "person")
                }
            
            
            OrdersView()
                .tag(AppViewModel.AppScreen.orders)
                .toolbar(.hidden, for: .tabBar)
                .tabItem {
                    Label("Orders", systemImage: "list.bullet")
                }                        
        }
        .t
        .navigationInsert(isActive: $appModel.sideBarActive) {
            SideBar()
        }
        .environmentObject(appModel)
        .environmentObject(orderModel)
    }
    
    @ViewBuilder
    private func Home() -> some View {
        NavigationStack {
            let content = fetchingModel.homeReceiver.content
            let images = fetchingModel.homeReceiver.images
            let result = unite(content, images)
            
            FetchingResultView(result) { content, images in
                HomeView(
                    header: images,
                    content: content,
                    category: $category,
                    filter: $filter
                )
            } failure: { error in
                Text(error.localizedDescription)
            }
        }
    }
    
    @ViewBuilder
    private func Catalog() -> some View {
        NavigationStack {
            let result = unite(
                fetchingModel.homeReceiver.content,
                fetchingModel.filterReceiver.colors,
                fetchingModel.filterReceiver.stickers,
                fetchingModel.filterReceiver.config
            )
            
            FetchingResultView(result) { content, colors, stickers, config in
                CatalogView(
                    categories: content.categories,
                    config: config,
                    colors: colors,
                    stickers: stickers,
                    category: $category,
                    filter: $filter
                )
            } failure: { error in
                Text(error.localizedDescription)
            }
            .navigationContent(title: "Catalog")
        }
    }
    
    @ViewBuilder
    private func Cart() -> some View {
        NavigationStack {
            CartView()
                .navigationContent(title: "Placing an Order")
        }
    }
}

#Preview {
    ContentView()
}
