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
    
    @AppStorage("pinned-tab") var pinnedTab: AppViewModel.AppScreen = .settings
    
    @StateObject private var appModel = AppViewModel()
    @StateObject private var orderModel = OrderViewModel()
    @StateObject private var favoriteModel = FavoriteViewModel()
    
    @EnvironmentObject var fetchingModel: FetchingViewModel
    @EnvironmentObject var userModel: UserViewModel
    
    @Environment(\.scenePhase) var phase
    
    var body: some View {
        TabView(selection: $appModel.screen) {
            Group {
                Home()
                    .tag(AppViewModel.AppScreen.home)
                
                Catalog()
                    .tag(AppViewModel.AppScreen.catalog)
                    .onDisappear {
                        Task.detached {
                            async let favorite: () = favoriteModel.save()
                            async let cart: () = orderModel.save()
                            
                            _ = await (favorite, cart)
                        }
                    }
                
                Favorites()
                    .tag(AppViewModel.AppScreen.favorites)
                    .onDisappear {
                        Task.detached {
                            async let favorite: () = favoriteModel.save()
                            async let cart: () = orderModel.save()
                            
                            _ = await (favorite, cart)
                        }
                    }
                
                Cart()
                    .tag(AppViewModel.AppScreen.cart)
                    .onDisappear {
                        Task.detached {
                            async let favorite: () = favoriteModel.save()
                            async let cart: () = orderModel.save()
                            
                            _ = await (favorite, cart)
                        }
                    }
                
                UserView()
                    .tag(AppViewModel.AppScreen.settings)
                    .hideMoreTab()
                
                OrdersView()
                    .tag(AppViewModel.AppScreen.orders)
                    .hideMoreTab()
                
                SupportView(supportModel: .init(with: userModel.user))
                    .tag(AppViewModel.AppScreen.support)
                    .tabBarInsets()
                    .hideMoreTab()
            }
            .toolbar(.hidden, for: .tabBar)
        }
        .tabBarInsert(selection: $appModel.screen, pinned: $pinnedTab)
        .navigationInsert(isActive: $appModel.sideBarActive) {
            SideBar()
        }
        .environmentObject(appModel)
        .environmentObject(orderModel)
        .environmentObject(favoriteModel)
        .environment(\.locales, fetchingModel.localesReceiver.result.value ?? [])
        .task {
            async let favorite: () = favoriteModel.fetch()
            async let cart: () = orderModel.fetch()
            
            _ = await (favorite, cart)
        }
        .onChange(of: phase) { oldValue, newValue in
            let fromActive = [.active, .inactive].contains(oldValue)
            let toInactive = [.inactive, .background].contains(newValue)
            
            guard fromActive && toInactive else { return }
            
            Task.detached {
                async let favorite: () = favoriteModel.save()
                async let cart: () = orderModel.save()
                
                _ = await (favorite, cart)
            }
        }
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
