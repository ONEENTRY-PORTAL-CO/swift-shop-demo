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
                .tabItem { Label("Home", systemImage: "house") }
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
}

#Preview {
    ContentView()
}
