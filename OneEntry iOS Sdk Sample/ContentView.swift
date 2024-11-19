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
    @StateObject var localeModel = SystemLocalizationViewModel()
        
    var body: some View {
        ZStack {
            switch authModel.user {
                case .loading:
                    ProgressView()
                        .task(authModel.fetchUser)
                    
                default:
                    DataFetchingView()
                        .environmentObject(authModel)
            }
        }
        .environment(\.locale, .init(identifier: locale ?? "en_US"))
        .environment(\.localizations, localeModel.localizations)
        .task {
            Locale.selected = .init(identifier: locale ?? "en_US")
            
            await localeModel.fetchLocalizations()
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
