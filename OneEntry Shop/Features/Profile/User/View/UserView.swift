//
//  UserView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 29.07.2024.
//

import SwiftUI

struct UserView: View {
    @StateObject var userModel: UserViewModel
    
    @State var presented = false
    @FocusState var focused: Bool
    
    @Environment(\.localizations) var localizations
    
    // MARK: - Localizations and Texts
    var deletionSubmit: LocalizedStringKey {
        let `default` = "Are you sure you want to delete your account?"
        let string = localizations["account_deletion_submit"] ?? `default`
        
        return string.localized
    }
    
    var deletionSubmitMessage: LocalizedStringKey {
        let `default` = "The account is deleted manually and takes up to 7 business days"
        let string = localizations["account_deletion_submit_message"] ?? `default`
        
        return string.localized
    }
    
    var deletionSubmitButton: LocalizedStringKey {
        let `default` = "Yes, I want to delete the account! 😢"
        let string = localizations["account_deletion_submit_button"] ?? `default`
        
        return string.localized
    }
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 30) {
                Image("logo.small")
                
                FormView()
                    .focused($focused)
                
                VStack {
                    AuthButton(title: "REMOVE ACCOUNT") {
                        presented.toggle()
                    }
                    .weight(.light)
                    .fill(.red)
                    .foregroundStyle(.red)
                    
                    AuthButton(title: userModel.shouldSave ? "SAVE" : "LOG OUT") {
                        let shouldSave = userModel.shouldSave
                        let save = userModel.save
                        let logout = userModel.logout
                        
                        Task(operation: shouldSave ? save : logout)
                    }
                    .weight(.bold)
                    .loadable(userModel.loading)
                    .foregroundColor(.white)
                    .animation(.snappy, value: userModel.loading)
                    .animation(.snappy, value: userModel.shouldSave)
                }
            }
            .padding()
        }
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
        .alert(isPresented: $presented) {
            Alert(
                title: Text(deletionSubmit),
                message: Text(deletionSubmitMessage),
                primaryButton: .destructive(Text(deletionSubmitButton)) { Task(operation: userModel.delete) },
                secondaryButton: .cancel()
            )
        }
        .toolbar {
            ToolbarItem(placement: .keyboard) {
                Button("Done") {
                    focused = false
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
        .tabBarInsets()
    }
    
    @ViewBuilder
    private func FormView() -> some View {
        let warningDescription = "You should save the data, otherwise it will be lost.".localized
        let nameFailureMessage = userModel.nameFailureMessage?.localized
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
            
            UnderlinedTextField("Phone", text: $userModel.formattedPhone)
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
        UserView(userModel: .init(.preview))
            .environmentObject(UserViewModel(.preview))
    }
}
