//
//  AppNavigationView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import SwiftUI

struct AppNavigationView: View {
    @EnvironmentObject var fetchingModel: FetchingViewModel
    
    var body: some View {
        TabView {
            Home()
                .tabItem {
                    Label("Home", systemImage: "house")
                }
            
            Catalog()
                .tabItem {
                    Label("Catalog", systemImage: "square.grid.2x2.fill")
                }
            
            Favorites()
                .tabItem {
                    Label("Favorites", systemImage: "heart")
                }
        }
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
                    .environmentObject(CatalogViewModel(from: result))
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
