//
//  AppNavigationView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import SwiftUI

struct AppNavigationView: View {
    @ObservedObject var appModel = AppViewModel()
    @ObservedObject var sortModel = ProductsProcessViewModel()
    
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
        .animation(.default, value: appModel.screen)
        .environmentObject(appModel)
        .environmentObject(sortModel)
    }
    
    @ViewBuilder
    private func Home() -> some View {
        switch fetchingModel.homeReceiver.result {
            case .success(let result):
                HomeView()
                    .environmentObject(HomeViewModel(from: result))
                
            case .loading:
                ProgressView()
                
            case .failure(let error):
                Text(error.localizedDescription)
        }
    }
    
    @ViewBuilder
    private func Catalog() -> some View {
        switch fetchingModel.catalogReceiver.result {
            case .success(let result):
                CatalogView()
                    .environmentObject(CatalogViewModel(from: result, sortModel: sortModel))
                
            case .failure(let error):
                Text(error.localizedDescription)
                
            case .loading:
                ProgressView()
        }
    }
}

#Preview {
    ContentView()
}
