//
//  VerificationView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 22.07.2024.
//

import SwiftUI

struct VerificationView: View {
    @ObservedObject var verificationModel: VerificationViewModel
    
    var login: String
    var password: String
    
    @Environment(\.localizations) var localizations
    
    init(
        _ identifier: String,
        login: String,
        password: String,
        lifetime: Int = 120,
        length: Int = 6
    ) {
        self.login = login
        self.password = password
        self.verificationModel = .init(identifier: identifier, lifetime: lifetime, length: length)
    }
    
    var body: some View {
        VStack {
            Section {
                OTPView(
                    quantity: verificationModel.codeLength,
                    code: $verificationModel.code
                )
                .border(verificationModel.border)                
            } header: {
                OptionalText(localizations["enter_otp_code"]?.localized)
                    .font(.callout)
                    .foregroundStyle(.gray)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } footer: {
                HStack {
                    OptionalText(localizations["receive_otp_text"]?.localized)
                    
                    if verificationModel.showTimer {
                        Text(timerInterval: verificationModel.codeLifeInterval)
                    } else {
                        Button {
                            Task(operation: verificationModel.resend)
                        } label: {
                            OptionalText(localizations["resend_text"]?.localized)
                                .bold()
                                .foregroundStyle(.accent)
                        }
                    }
                }
                .font(.callout)
                .foregroundStyle(.gray)
                .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
        .tabBarVisible(false)
        .navigationTitle(localizations["verification"] ?? "Verification")
        .navigationBarTitleDisplayMode(.inline)
        .frame(maxHeight: .infinity)
        .safeAreaInset(edge: .bottom) {
            AuthButton(title: "Verify now") {
                Task {
                    await verificationModel.activate(email: login, password: password)
                }
            }
            .weight(.bold)
            .loadable(verificationModel.loading)
            .tint(.white)
            .animation(.snappy, value: verificationModel.loading)
        }
        .padding()
    }
}

#Preview {
    VerificationView("danilov985@icloud.com", login: "artikdanilov@gmail.com", password: "password")
}
