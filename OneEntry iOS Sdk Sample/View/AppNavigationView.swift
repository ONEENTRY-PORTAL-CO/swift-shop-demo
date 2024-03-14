//
//  AppNavigationView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import SwiftUI
import FetchingResult
import Navigation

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
        .navigationInsert(defaultTabBarDisabled: false) {
            SideBarItem {
                SideBar()
                    .environmentObject(appModel)
            }
        }
    }
    
    @ViewBuilder
    private func Home() -> some View {
        FetchingResultView(fetchingModel.homeReceiver.result) { result in
            HomeView()
                .environmentObject(HomeViewModel(from: result))
        } failure: { error in
            Text(error.localizedDescription)
        }
    }
    
    @ViewBuilder
    private func Catalog() -> some View {
        FetchingResultView(fetchingModel.catalogReceiver.result) { result in
            CatalogView()
                .environmentObject(CatalogViewModel(from: result, sortModel: sortModel))
        } failure: { error in
            Text(error.localizedDescription)
        }
    }
}

#Preview {
    ContentView()
}
