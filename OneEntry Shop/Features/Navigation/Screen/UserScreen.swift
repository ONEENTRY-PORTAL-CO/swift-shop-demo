//
//  UserScreen.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 11/8/24.
//

import SwiftUI

struct UserScreen: View {
    @State var presented = true
    
    @EnvironmentObject var authModel: AuthViewModel
    @EnvironmentObject var appModel: AppViewModel
    
    var body: some View {
        switch authModel.user {
            case .authenticated(let user):
                UserView(userModel: .init(user))
            default:
                Rectangle()
                    .fill(.background)
                    .ignoresSafeArea()
                    .onAppear {
                        presented = true
                    }
                    .onChange(of: presented) { _, presented in
                        guard !presented else { return }
                        
                        appModel.screen = .home
                    }
                    .fullScreenCover(isPresented: $presented) {
                        NavigationStack {
                            AccountManagementView()
                                .dismiss()
                        }
                    }
        }
    }
}

#Preview {
    UserScreen()
}
