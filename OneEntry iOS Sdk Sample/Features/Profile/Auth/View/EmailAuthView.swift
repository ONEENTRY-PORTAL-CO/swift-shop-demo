//
//  EmailAuthView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 28.07.2024.
//

import SwiftUI

struct EmailAuthView: View {
    @State private var destination: Destination?
    @FocusState private var focus: Focus?
    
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
        .onSubmit(of: .text) {
            focus.next()
        }
        .tabBarVisible(false)
    }
    
    @ViewBuilder
    private func Form() -> some View {
        let emailMessage = authModel.emailMessage
        let passwordMessage = authModel.passwordMessage
        
        UnderlinedTextField("E-Mail", text: $authModel.email)
            .placeholder("oneentry@example.com")
            .failure(
                emailMessage != nil,
                title: "Incorrect email",
                description: emailMessage?.localized
            )
            .textContentType(.username)
            .textInputAutocapitalization(.never)
            .keyboardType(.emailAddress)
            .animation(.easeInOut, value: emailMessage)
            .focused($focus, equals: .email)
        
        UnderlinedTextField("Password", text: $authModel.password)
            .placeholder("password")
            .secure()
            .failure(
                passwordMessage != nil,
                title: "Incorrect email",
                description: passwordMessage?.localized
            )
            .textContentType(.password)
            .textInputAutocapitalization(.never)
            .animation(.easeInOut, value: passwordMessage)
            .focused($focus, equals: .password)
    }
    
    @ViewBuilder
    private func NavigationButtons() -> some View {
        AuthButton(title: "SIGN IN") {
            Task(operation: authModel.signIn)
        }
        .weight(.bold)
        .loadable(authModel.loading)
        .foregroundStyle(.white)
        .opacity(authModel.isValid ? 1 : 0.5)
        .disabled(!authModel.isValid)
        .animation(.snappy, value: authModel.loading)
        .animation(.snappy, value: authModel.isValid)
        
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
    
    enum Focus {
        case email
        case password
    }
}

extension EmailAuthView.Focus? {
    mutating func next() {
        switch self {
            case .none:
                self = .email
            case .email:
                self = .password
            case .password:
                self = nil
        }
    }
}

#Preview {
    NavigationStack {
        EmailAuthView()
    }
}
