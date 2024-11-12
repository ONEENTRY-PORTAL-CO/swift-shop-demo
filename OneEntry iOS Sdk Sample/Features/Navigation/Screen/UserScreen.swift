//
//  UserScreen.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 11/8/24.
//

import SwiftUI

struct UserScreen: View {
    @EnvironmentObject var authModel: AuthViewModel
    
    var body: some View {
        NavigationStack {
            switch authModel.user {
                case .authenticated(let user):
                    UserView(userModel: .init(user))
                default:
                    AccountManagementView()
            }
        }
    }
}

#Preview {
    UserScreen()
}
