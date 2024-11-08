//
//  CartScreen.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 11/8/24.
//

import SwiftUI

struct CartScreen: View {
    @EnvironmentObject var authModel: AuthViewModel
    
    var body: some View {
        switch authModel.user {
            case .authenticated(let user):
                NavigationStack {
                    CartView(user: user)
                        .navigationContent(title: "Placing an Order")
                }
            default:
                AccountManagementView()
        }
    }
}

#Preview {
    CartScreen()
}
