//
//  AppNavigationView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import SwiftUI
import FetchingResult

struct AppNavigationView: View {
    @StateObject var appModel = AppViewModel()
    @StateObject var productsModel = ProductsProcessViewModel()
    
    @EnvironmentObject var fetchingModel: FetchingViewModel
    
    var body: some View {
        TabView(selection: $appModel.screen) {
            Home()
                .tag(AppViewModel.AppScreen.home)
                .tabItem {
                    Label("Home", systemImage: "house")
                }
            
            Catalog()
                .tag(AppViewModel.AppScreen.catalog)
                .tabItem {
                    Label("Catalog", systemImage: "square.grid.2x2.fill")
                }
            
            Favorites()
                .tag(AppViewModel.AppScreen.favorites)
                .tabItem {
                    Label("Favorites", systemImage: "heart")
                }
            
            SettingsView()
                .tag(AppViewModel.AppScreen.settings)
                .tabItem {
                    Label("Profile", systemImage: "person")
                }
        }        
        .navigationInsert(isActive: $appModel.sideBarActive) {
            SideBar()
        }        
        .environmentObject(appModel)
        .environmentObject(productsModel)
    }
    
    @ViewBuilder
    private func Home() -> some View {
        NavigationStack {
            let content = fetchingModel.homeReceiver.content
            let images = fetchingModel.homeReceiver.images
            let result = unite(content, images)
            
            FetchingResultView(result) { content, images in
                HomeView(images: images, homeModel: HomeViewModel(from: content))
            } failure: { error in
                Text(error.localizedDescription)
            }
        }
    }
    
    @ViewBuilder
    private func Catalog() -> some View {
        NavigationStack {
            FetchingResultView(fetchingModel.catalogReceiver.result) { result in
                CatalogView(catalogModel: .init(from: result, sortModel: productsModel))                                        
            } failure: { error in
                Text(error.localizedDescription)
            }
            .navigationContent(title: "Catalog")
        }
    }
}

#Preview {
    ContentView()
}
