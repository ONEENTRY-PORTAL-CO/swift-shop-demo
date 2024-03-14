//
//  ContentView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 28.02.2024.
//

import SwiftUI

struct ContentView: View {
    @ObservedObject var fetchingModel = FetchingViewModel()
    
    var body: some View {
        switch fetchingModel.status {
            case .success:
                AppNavigationView()
                    .environmentObject(fetchingModel)
                
            case .failure(let error):
                FailureView(message: error.localizedDescription)
                
            case .loading:
                LoadingView()
                    .task { await fetchingModel.fetch() }
        }
    }
}

#Preview {
    ContentView()
}
