//
//  ContentView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 28.02.2024.
//

import SwiftUI
import FetchingResult

struct ContentView: View {
    @AppStorage("locale-identifier") var locale: String?
    
    @StateObject var authModel = AuthViewModel()
    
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
        .environment(\.locale, .init(identifier: locale ?? Locale.current.identifier))
        .onAppear {
            Locale.selected = if let locale {
                .init(identifier: locale)
            } else {
                .current
            }
        }
        .onReceive(
            NotificationCenter.default
                .publisher(for: Locale.localeDidChangeNotification)
                .compactMap { $0.object as? Locale }
        ) { locale in
            self.locale = locale.identifier
        }
    }
}

#Preview {
    ContentView()
}
