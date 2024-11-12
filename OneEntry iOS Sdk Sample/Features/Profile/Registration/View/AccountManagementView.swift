//
//  AccountManagementView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 19.07.2024.
//

import SwiftUI

struct AccountManagementView: View {
    @State var destination: Destination? = nil
    
    var _dismissVisible = false
    
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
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
        .overlay(alignment: .topTrailing) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 30, height: 30)
                    .foregroundStyle(Color(.secondaryLabel), Color(.tertiarySystemFill))
            }
            .opacity(_dismissVisible ? 1 : 0)
        }
        .padding()
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(item: $destination) { destination in
            switch destination {
                case .email:
                    EmailAuthView()
                case .signUp:
                    CreatingAccountView()
            }
        }
        .onReceive(
            NotificationCenter.default.publisher(for: EmailAuthViewModel.didFinishAuthorization)
        ) { _ in
            destination = nil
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
    func dismiss(_ visible: Bool = true) -> Self {
        var view = self
        view._dismissVisible = visible
        
        return view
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
            .dismiss()
    }
}
