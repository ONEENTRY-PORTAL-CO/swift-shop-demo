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
    
    var localizations: [String : String] { registrationModel.localizations }
    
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
        .tabBarVisible(false)
        .scrollIndicators(.hidden, axes: .vertical)
        .task {
            await registrationModel.fetchLocalizations(from: "reg")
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
            
            UnderlinedTextField(localizations["phone_reg"], text: $registrationModel.formattedPhone)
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
            
            UnderlinedTextField(localizations["email_reg"], text: $registrationModel.email)
                .placeholder("oneentry@sample.com")
                .failure(
                    emailFailureMessage != nil,
                    title: "Problems with e-mail",
                    description: emailFailureMessage?.localized
                )
                .focused($focus, equals: .email)
                .textContentType(.username)
                .textInputAutocapitalization(.never)
                .keyboardType(.emailAddress)
                .submitLabel(.next)
                .animation(.snappy, value: emailFailureMessage)
            
            UnderlinedTextField(localizations["password_reg"], text: $registrationModel.password)
                .placeholder("password")
                .secure()
                .failure(
                    passwordFailureMessage != nil,
                    title: "Problems with password",
                    description: passwordFailureMessage?.localized
                )
                .focused($focus, equals: .password)
                .textContentType(.newPassword)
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
            
            UnderlinedTextField(localizations["address_reg"], text: $registrationModel.address)
                .placeholder("New York")
                .focused($focus, equals: .address)
                .textContentType(.fullStreetAddress)
                .submitLabel(.next)
            
            UnderlinedTextField(localizations["name_reg"], text: $registrationModel.name)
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
            case .password: .confirmation
            case .confirmation: .address
            case .address: .name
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
