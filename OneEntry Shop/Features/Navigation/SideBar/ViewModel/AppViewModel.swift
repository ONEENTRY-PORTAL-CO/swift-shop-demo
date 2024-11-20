//
//  AppViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 08.03.2024.
//

import SwiftUI
import Combine

@MainActor
final class AppViewModel: ObservableObject {
    @Published var sideBarActive = false
    @Published var screen: AppScreen = .home    
}

extension AppViewModel {
    enum AppScreen: String {
        case home
        case catalog = "shop"
        case favorites = "favorites"
        case cart
        case settings = "profile"
        case orders
        case support = "contact_us"
    }
}

extension AppViewModel.AppScreen: TabItem {
    var id: Self { self }
    
    var defaultLabel: some View {
        switch self {
            case .home:
                SwiftUI.Label("Home", systemImage: "house")
            case .catalog:
                SwiftUI.Label("Catalog", systemImage: "square.grid.2x2")
            case .favorites:
                SwiftUI.Label("Favorites", systemImage: "heart")
            case .cart:
                SwiftUI.Label("Cart", systemImage: "cart")
            case .settings:
                SwiftUI.Label("Profile", systemImage: "person")
            case .orders:
                SwiftUI.Label("My Orders", systemImage: "list.bullet.clipboard")
            case .support:
                SwiftUI.Label("Support", systemImage: "person.2.badge.gearshape")
        }
    }
}
