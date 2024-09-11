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
    @StateObject private var appModel = AppViewModel()
    
    var body: some View {
        ZStack {
            switch authModel.user {
                case .authenticated(let user):
                    DataFetchingView(userModel: .init(user))
                    
                case .unauthenticated:
                    AccountManagementView()
                    
                case .loading:
                    ProgressView()
                        .task(authModel.fetchUser)
            }
        }
        .environment(\.locale, appModel.locale)
        .environmentObject(appModel)
    }
}

#Preview {
    ContentView()
}
