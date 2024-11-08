//
//  FavoritesScreen.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 11/8/24.
//

import SwiftUI

struct FavoritesScreen: View {
    @EnvironmentObject var authModel: AuthViewModel
    
    var body: some View {
        switch authModel.user {
            case .authenticated(_):
                Favorites()
            default:
                AccountManagementView()
        }
    }
}

#Preview {
    FavoritesScreen()
}
