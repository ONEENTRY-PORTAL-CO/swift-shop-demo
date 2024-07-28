//
//  EmailAuthView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 28.07.2024.
//

import SwiftUI

struct EmailAuthView: View {
    @State private var destination: Destination?
    
    @ObservedObject private var authModel = EmailAuthViewModel()
    
    var body: some View {
        VStack(spacing: 20) {
            Form()
            
            Spacer()
            
            NavigationButtons()
        }
        .padding()
        .navigationTitle("Email Auth")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(item: $destination) { destination in
            switch destination {
                case .resetPassword:
                    Text("Password reseting")
                case .createAccount:
                    CreatingAccountView()
            }
        }
    }
    
    @ViewBuilder
    private func Form() -> some View {
        UnderlinedTextField("Email", text: $authModel.email)
            .placeholder("oneentry@example.com")
            .textContentType(.emailAddress)
            .keyboardType(.emailAddress)
        
        UnderlinedTextField("Password", text: $authModel.password)
            .placeholder("password")
            .secure()
            .textContentType(.password)
    }
    
    @ViewBuilder
    private func NavigationButtons() -> some View {
        AuthButton(title: "SIGN IN") {
            Task(operation: authModel.signIn)
        }
        .weight(.bold)
        .loadable(authModel.loading)
        .foregroundStyle(.white)
        
        HStack {
            Text("Forgot Password?")
                .font(.subheadline)
                .foregroundStyle(.gray)
            
            Spacer()
            
            Button {
                destination = .resetPassword
            } label: {
                Text("Reset Password")
                    .underline()
                    .font(.subheadline)
            }
        }
        
        AuthButton(title: "CREATE AN ACCOUNT") {
            destination = .createAccount
        }
    }
}

extension EmailAuthView {
    enum Destination {
        case resetPassword
        case createAccount
    }
}

#Preview {
    NavigationStack {
        EmailAuthView()
    }
}
