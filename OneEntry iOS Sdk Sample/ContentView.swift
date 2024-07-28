//
//  ContentView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 28.02.2024.
//

import SwiftUI
import FetchingResult

struct ContentView: View {
    @StateObject var fetchingModel = FetchingViewModel()
    @StateObject var authModel = AuthViewModel()
    
    var body: some View {
        FetchingResultView(authModel.user) { user in
            Group {
                switch fetchingModel.status {
                    case .success:
                        AppNavigationView()
                            .environmentObject(fetchingModel)
                        
                    case .failure(let error):
                        FailureView(error: error)
                        
                    case .loading:
                        LoadingView()
                            .task { await fetchingModel.fetch() }
                }
            }
        } loading: {
            ProgressView()
                .task(authModel.fetchUser)
        } failure: { _ in
            NavigationStack {
                AccountManagementView()
            }
        }
    }
}

#Preview {
    ContentView()
}
