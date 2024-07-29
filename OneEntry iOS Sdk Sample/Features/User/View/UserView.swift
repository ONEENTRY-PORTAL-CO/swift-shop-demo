//
//  UserView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 29.07.2024.
//

import SwiftUI

struct UserView: View {
    @EnvironmentObject var userModel: UserViewModel
    
    var user: User { userModel.user }
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack {
                UnderlinedTextField("First name", text: .constant(user.name))
                UnderlinedTextField("Surname", text: .constant(user.surname))
                UnderlinedTextField("E-main", text: .constant(user.email))
                UnderlinedTextField("Phone", text: .constant(user.phone))
            }
            .padding()
        }
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            AuthButton(title: "LOG OUT") {
                Task(operation: userModel.logout)
            }
            .weight(.bold)
            .loadable(userModel.loading)
            .foregroundColor(.white)
            .padding()
            .animation(.snappy, value: userModel.loading)
        }
    }
}

#Preview {
    NavigationStack {
        UserView()
            .environmentObject(UserViewModel(.preview))
    }
}
