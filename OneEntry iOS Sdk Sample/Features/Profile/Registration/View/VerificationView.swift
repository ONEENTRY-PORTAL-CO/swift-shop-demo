//
//  VerificationView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 22.07.2024.
//

import SwiftUI

struct VerificationView: View {
    @ObservedObject var verificationModel: VerificationViewModel
    
    init(_ identifier: String, lifetime: Int = 120, length: Int = 6) {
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
                Text("Enter your OTP code here")
                    .font(.callout)
                    .foregroundStyle(.gray)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } footer: {
                HStack {
                    Text("Did not receive the OTP?")
                    
                    if verificationModel.showTimer {
                        Text(timerInterval: verificationModel.codeLifeInterval)
                    } else {
                        Button("RESEND") {
                            Task(operation: verificationModel.resend)
                        }
                        .bold()
                        .foregroundStyle(.accent)
                    }
                }
                .font(.callout)
                .foregroundStyle(.gray)
                .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
        .navigationTitle("Verification")
        .navigationBarTitleDisplayMode(.inline)
        .frame(maxHeight: .infinity)
        .safeAreaInset(edge: .bottom) {
            AuthButton(title: "Verify now") {
                Task(operation: verificationModel.activate)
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
    VerificationView("danilov985@icloud.com")
}
