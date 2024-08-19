//
//  AppViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 08.03.2024.
//

import Foundation

final class AppViewModel: ObservableObject {
    @Published var sideBarActive = false
    @Published var screen: AppScreen = .home
    
    // MARK: - Screen that can be accessed using the TabView
    enum AppScreen {
        case home, catalog, settings, favorites, orders, cart
    }
}
