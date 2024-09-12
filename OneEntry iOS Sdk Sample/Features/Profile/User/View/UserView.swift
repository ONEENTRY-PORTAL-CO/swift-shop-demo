//
//  UserView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 29.07.2024.
//

import SwiftUI

struct UserView: View {
    @EnvironmentObject var userModel: UserViewModel
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 30) {
                Image("logo.small")
                
                FormView()
            }
            .padding()
        }
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            AuthButton(title: userModel.shouldSave ? "SAVE" : "LOG OUT") {
                let shouldSave = userModel.shouldSave
                let save = userModel.save
                let logout = userModel.logout
                
                Task(operation: shouldSave ? save : logout)
            }
            .weight(.bold)
            .loadable(userModel.loading)
            .foregroundColor(.white)
            .padding()
            .animation(.snappy, value: userModel.loading)
            .animation(.snappy, value: userModel.shouldSave)
        }
        .tabBarInsets()
    }
    
    @ViewBuilder
    private func FormView() -> some View {
        let warningDescription = "You should save the data, otherwise it will be lost.".localized
        let nameFailureMessage = userModel.nameFailureMessage?.localized
        let surnameFailureMessage = userModel.surnameFailureMessage?.localized
        let emailFailureMessage = userModel.emailFailureMessage?.localized
        let phoneFailureMessage = userModel.phoneFailureMessage?.localized
        
        VStack {
            UnderlinedTextField("First name", text: $userModel.name)
                .placeholder("One")
                .failure(
                    userModel.nameChanged || nameFailureMessage != nil,
                    title: nameFailureMessage != nil ? "Invalid name" : "Save the name",
                    description: nameFailureMessage ?? warningDescription,
                    accent: nameFailureMessage != nil ? .red : .orange
                )
                .textContentType(.name)
            
            UnderlinedTextField("Surname", text: $userModel.surname)
                .placeholder("Entry")
                .failure(
                    userModel.surnameChanged || surnameFailureMessage != nil,
                    title: surnameFailureMessage != nil ? "Invalid surname" : "Save the surname",
                    description: surnameFailureMessage ?? warningDescription,
                    accent: surnameFailureMessage != nil ? .red : .orange
                )
                .textContentType(.familyName)
            
            UnderlinedTextField("E-Mail", text: $userModel.email)
                .placeholder("oneentry@cloud.com")
                .failure(
                    userModel.emailChanged || emailFailureMessage != nil,
                    title: emailFailureMessage != nil ? "Invalid email" : "Save the email",
                    description: emailFailureMessage ?? warningDescription,
                    accent: emailFailureMessage != nil ? .red : .orange
                )
                .textInputAutocapitalization(.never)
                .textContentType(.emailAddress)
            
            UnderlinedTextField("Phone", text: userModel.value)
                .placeholder("00000000000")
                .failure(
                    userModel.phoneChanged || phoneFailureMessage != nil,
                    title: phoneFailureMessage != nil ? "Invalid phone" : "Save the phone",
                    description: phoneFailureMessage ?? warningDescription,
                    accent: phoneFailureMessage != nil ? .red : .orange
                )
                .textInputAutocapitalization(.never)
                .textContentType(.telephoneNumber)
            
            UnderlinedTextField("Address (optional)", text: $userModel.address)
                .placeholder("New York")
                .failure(
                    userModel.addressChanged,
                    title: "Save the address",
                    description: warningDescription,
                    accent: .orange
                )
                .textContentType(.fullStreetAddress)
        }
    }
}

#Preview {
    NavigationStack {
        UserView()
            .environmentObject(UserViewModel(.preview))
    }
}
