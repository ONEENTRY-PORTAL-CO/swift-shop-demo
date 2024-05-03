//
//  AppNavigationView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import SwiftUI
import FetchingResult

struct AppNavigationView: View {
    @State private var category: Category = .all
    
    @StateObject private var appModel = AppViewModel()
    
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
    }
    
    @ViewBuilder
    private func Home() -> some View {
        NavigationStack {
            let content = fetchingModel.homeReceiver.content
            let images = fetchingModel.homeReceiver.images
            let result = unite(content, images)
            
            FetchingResultView(result) { content, images in
                HomeView(header: images, content: content, category: $category)
            } failure: { error in
                Text(error.localizedDescription)
            }
        }
    }
    
    @ViewBuilder
    private func Catalog() -> some View {
        NavigationStack {
            FetchingResultView(fetchingModel.homeReceiver.content) { content in
                CatalogView(categories: content.categories, category: $category)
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
