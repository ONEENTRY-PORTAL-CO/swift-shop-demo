//
//  OrdersScreen.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 11/8/24.
//

import SwiftUI

struct OrdersScreen: View {
    @EnvironmentObject var authModel: AuthViewModel
    
    var body: some View {
        NavigationStack {
            switch authModel.user {
                case .authenticated(let user):
                    OrdersView(user: user)
                        .navigationContent(title: "My Orders")
                default:
                    AccountManagementView()
            }
        }
    }
}

#Preview {
    OrdersScreen()
}
