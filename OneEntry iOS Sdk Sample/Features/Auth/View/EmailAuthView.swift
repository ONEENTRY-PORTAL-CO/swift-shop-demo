//
//  EmailAuthView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 28.07.2024.
//

import SwiftUI

struct EmailAuthView: View {
    @State private var destination: Destination?
    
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
        UnderlinedTextField("Email", text: .constant(""))
            .placeholder("oneentry@example.com")
        
        UnderlinedTextField("Password", text: .constant(""))
            .placeholder("password")
            .secure()
    }
    
    @ViewBuilder
    private func NavigationButtons() -> some View {
        AuthButton(title: "SIGN IN") {
            
        }
        .weight(.bold)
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
