//
//  CreatingAccountView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 19.07.2024.
//

import SwiftUI
import Combine

struct CreatingAccountView: View {
    @StateObject var registrationModel = RegistrationViewModel()
    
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
                Task(operation: registrationModel.signUp)
            }
            .weight(.bold)
            .loadable(registrationModel.loading)
            .tint(.white)
            .padding()
            .opacity(focus == nil ? 1 : 0)
            .animation(.snappy, value: registrationModel.loading)
        }
        .toolbar {
            ToolbarItem(placement: .keyboard) {
                Button("Done") {
                    focus = nil
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
        .navigationDestination(isPresented: $registrationModel.navigate) {
            VerificationView(
                registrationModel.email,
                lifetime: registrationModel.codeLifetime,
                length: registrationModel.codeLength
            )
        }
    }
    
    @ViewBuilder
    private func FormView() -> some View {
        VStack(spacing: 20) {
            UnderlinedTextField("Your phone", text: registrationModel.value)
                .placeholder("+0 (000) 000-00-00")
                .focused($focus, equals: .phone)
                .textContentType(.telephoneNumber)
                .keyboardType(.phonePad)
                .submitLabel(.next)
            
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
        case phone, email, password, confirmation, name, surname
    }
}

extension CreatingAccountView.Focus? {
    mutating func nextValue() {
        self = switch self {
            case .phone: .email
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
