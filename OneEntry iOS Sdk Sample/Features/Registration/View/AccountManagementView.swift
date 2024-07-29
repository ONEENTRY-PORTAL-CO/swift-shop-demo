//
//  AccountManagementView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 19.07.2024.
//

import SwiftUI

struct AccountManagementView: View {
    @State private var destination: Destination? = nil
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 35) {
                Image("logo.small")
                    .resizable()
                    .scaledToFit()
                    .frame(idealWidth: 200, idealHeight: 200)
                    .fixedSize()
                
                Text("Sign in or create account to quickly manage order")
                    .font(.title3)
                    .foregroundStyle(.gray)
                
                ButtonsView()
                    .frame(maxHeight: .infinity)
            }
            .padding()
            .navigationTitle("Auth")
            .toolbar(.hidden)
            .navigationDestination(item: $destination) { destination in
                switch destination {
                    case .email:
                        EmailAuthView()
                    case .signUp:
                        CreatingAccountView()
                }
            }
            .onReceive(
                NotificationCenter.default
                    .publisher(for: VerificationViewModel.didFinishActivation)
            ) { _ in
                destination = nil
            }
        }
    }
    
    @ViewBuilder
    private func ButtonsView() -> some View {
        VStack(spacing: 20) {
            AuthButton(title: "Login With Email", image: .init(systemName: "envelope")) {
                destination = .email
            }
            .weight(.bold)
            .foregroundStyle(.white)
            
            AuthButton(title: "CREATE AN ACCOUNT") {
                destination = .signUp
            }
            .foregroundStyle(.accent)
        }
        .buttonStyle(.plain)
    }
}

extension AccountManagementView {
    enum Destination: Hashable {
        case email, signUp
    }
}

#Preview {
    NavigationStack {
        AccountManagementView()
    }
}
