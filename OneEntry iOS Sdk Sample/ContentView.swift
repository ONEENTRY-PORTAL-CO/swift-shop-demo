//
//  ContentView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 28.02.2024.
//

import SwiftUI
import FetchingResult

struct ContentView: View {
    @StateObject var authModel = AuthViewModel()
    
    var body: some View {
        switch authModel.user {
            case .authenticated(let user):
                DataFetchingView()
                    .environmentObject(UserViewModel(user))
                
            case .unauthenticated:
                AccountManagementView()
                
            case .loading:
                ProgressView()
                    .task(authModel.fetchUser)
        }
    }
}

#Preview {
    ContentView()
}
