//
//  AppNavigationView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import SwiftUI
import FetchingResult

struct AppNavigationView: View {
    @ObservedObject var appModel = AppViewModel()
    @ObservedObject var productsModel = ProductsProcessViewModel()
    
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
            FetchingResultView(fetchingModel.homeReceiver.result) { result in
                HomeView()
                    .environmentObject(HomeViewModel(from: result))
            } failure: { error in
                Text(error.localizedDescription)
            }
            .navigationContent(title: "Catalog")
        }
    }
    
    @ViewBuilder
    private func Catalog() -> some View {
        NavigationStack {
            FetchingResultView(fetchingModel.catalogReceiver.result) { result in
                let model = CatalogViewModel(from: result, sortModel: productsModel)
                
                return CatalogView()
                    .environmentObject(model)
                    .environmentObject(model.searchModel)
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
