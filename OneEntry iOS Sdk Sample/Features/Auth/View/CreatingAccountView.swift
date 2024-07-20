//
//  CreatingAccountView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 19.07.2024.
//

import SwiftUI
import Combine

struct CreatingAccountView: View {
    @ObservedObject var registrationModel = RegistrationViewModel()
    
    @State private var height: CGFloat = .zero
    
    @FocusState private var focus: Focus?
    
    var body: some View {
        ScrollView {
            VStack {
                Text("Sign in or create account to quickly manage order")
                    .font(.subheadline)
                    .frame(height: 150)
                    .foregroundStyle(.gray)
                
                FormView()
            }
            .padding()
            .navigationTitle("Sign up")
            .navigationBarTitleDisplayMode(.inline)
            .onSubmit(of: .text) {
                focus.nextValue()
            }
        }
        .safeAreaInset(edge: .bottom) {
            AuthButton(title: "SIGN UP") {
                
            }
            .weight(.bold)
            .foregroundStyle(.white)
            .padding()
            .offset(y: height)
        }
        .onReceive(Publishers.keyboardHeight) {
            self.height = $0
        }
    }
    
    @ViewBuilder
    private func FormView() -> some View {
        VStack(spacing: 20) {
            UnderlinedTextField("Your e-mail", text: $registrationModel.email)
                .placeholder("oneentry@sample.com")
                .focused($focus, equals: .email)
                .textContentType(.emailAddress)
                .keyboardType(.emailAddress)
                .submitLabel(.next)
            
            UnderlinedTextField("Create password", text: $registrationModel.password)
                .placeholder("password")
                .secure()
                .focused($focus, equals: .password)
                .textContentType(.newPassword)
                .submitLabel(.next)
            
            UnderlinedTextField("Confirm password", text: $registrationModel.confirmation)
                .placeholder("password")
                .secure()
                .focused($focus, equals: .confirmation)
                .textContentType(.newPassword)
                .submitLabel(.next)
            
            UnderlinedTextField("First name", text: $registrationModel.name)
                .placeholder("ONE")
                .focused($focus, equals: .name)
                .textContentType(.name)
                .submitLabel(.next)
            
            UnderlinedTextField("Surname", text: $registrationModel.surname)
                .placeholder("ENTRY")
                .focused($focus, equals: .surname)
                .textContentType(.familyName)
                .submitLabel(.done)
        }
    }
}

extension CreatingAccountView {
    enum Focus {
        case email, password, confirmation, name, surname
    }
}

extension CreatingAccountView.Focus? {
    mutating func nextValue() {
        self = switch self {
            case .email: .password
            case .password: .confirmation
            case .confirmation: .name
            case .name: .surname
            case .surname: nil
            default: nil
        }
    }
}

#Preview {
    NavigationStack {
        CreatingAccountView()
    }
}
