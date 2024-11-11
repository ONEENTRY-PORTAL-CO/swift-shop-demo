//
//  CartScreen.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 11/8/24.
//

import SwiftUI

struct CartScreen: View {
    @EnvironmentObject var authModel: AuthViewModel
    
    var address: String {
        if case .authenticated(let user) = authModel.user {
            return user.address ?? ""
        }
        
        return ""
    }
    
    var body: some View {
        NavigationStack {
            CartView(address: address)
                .navigationContent(title: "Placing an Order")
        }
    }
}

#Preview {
    CartScreen()
}
