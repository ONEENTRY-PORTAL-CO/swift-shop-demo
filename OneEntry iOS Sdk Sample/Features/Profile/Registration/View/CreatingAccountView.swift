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
            .opacity(registrationModel.isValid ? 1 : 0.6)
            .disabled(!registrationModel.isValid)
            .animation(.snappy, value: registrationModel.loading)
            .animation(.snappy, value: registrationModel.isValid)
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
                login: registrationModel.email,
                password: registrationModel.password,
                lifetime: registrationModel.codeLifetime,
                length: registrationModel.codeLength
            )
        }
    }
    
    @ViewBuilder
    private func FormView() -> some View {
        VStack(spacing: 20) {
            let phoneMessage = registrationModel.phoneFailureMessage
            let emailFailureMessage = registrationModel.emailFailureMessage
            let passwordFailureMessage = registrationModel.passwordFailureMessage
            let confirmPasswordFailureMessage = registrationModel.confirmationFailureMessage
            let nameFailureMessage = registrationModel.nameFailureMessage
            
            UnderlinedTextField("Your phone", text: $registrationModel.formattedPhone)
                .placeholder("+0 (000) 000-00-00")
                .failure(
                    phoneMessage != nil,
                    title: "Problems with phone number",
                    description: phoneMessage?.localized
                )
                .focused($focus, equals: .phone)
                .textContentType(.telephoneNumber)
                .textInputAutocapitalization(.never)
                .keyboardType(.phonePad)
                .submitLabel(.next)
                .animation(.snappy, value: phoneMessage)
            
            UnderlinedTextField("Your e-mail", text: $registrationModel.email)
                .placeholder("oneentry@sample.com")
                .failure(
                    emailFailureMessage != nil,
                    title: "Problems with e-mail",
                    description: emailFailureMessage?.localized
                )
                .focused($focus, equals: .email)
                .textContentType(.emailAddress)
                .textInputAutocapitalization(.never)
                .keyboardType(.emailAddress)
                .submitLabel(.next)
                .animation(.snappy, value: emailFailureMessage)
            
            UnderlinedTextField("Your address (optional)", text: $registrationModel.address)
                .placeholder("New York")
                .focused($focus, equals: .address)
                .textContentType(.fullStreetAddress)
                .submitLabel(.next)
            
            UnderlinedTextField("Create password", text: $registrationModel.password)
                .placeholder("password")
                .secure()
                .failure(
                    passwordFailureMessage != nil,
                    title: "Problems with password",
                    description: passwordFailureMessage?.localized
                )
                .focused($focus, equals: .password)
                .textContentType(.password)
                .textInputAutocapitalization(.never)
                .submitLabel(.next)
                .animation(.snappy, value: passwordFailureMessage)
            
            UnderlinedTextField("Confirm password", text: $registrationModel.confirmation)
                .placeholder("password")
                .secure()
                .failure(
                    confirmPasswordFailureMessage != nil,
                    title: "Problems with password confirmation",
                    description: confirmPasswordFailureMessage?.localized
                )
                .focused($focus, equals: .confirmation)
                .textContentType(.newPassword)
                .textInputAutocapitalization(.never)
                .submitLabel(.next)
                .animation(.snappy, value: confirmPasswordFailureMessage)
            
            UnderlinedTextField("Name", text: $registrationModel.name)
                .placeholder("ONE")
                .failure(
                    nameFailureMessage != nil,
                    title: "Problems with name",
                    description: nameFailureMessage?.localized
                )
                .focused($focus, equals: .name)
                .textContentType(.name)
                .submitLabel(.next)
                .animation(.snappy, value: nameFailureMessage)
        }
    }
}

extension CreatingAccountView {
    enum Focus {
        case phone, email, address, password, confirmation, name
    }
}

extension CreatingAccountView.Focus? {
    mutating func nextValue() {
        self = switch self {
            case .phone: .email
            case .email: .address
            case .address: .password
            case .password: .confirmation
            case .confirmation: .name
            case .name: nil
            default: nil
        }
    }
}

#Preview {
    NavigationStack {
        CreatingAccountView()
    }
}
