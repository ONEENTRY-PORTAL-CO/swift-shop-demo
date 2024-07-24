//
//  VerificationView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 22.07.2024.
//

import SwiftUI

struct VerificationView: View {
    @EnvironmentObject var registrationModel: RegistrationViewModel
    
    var body: some View {
        VStack {
            Section {
                OTPView(
                    quantity: registrationModel.codeLength,
                    code: $registrationModel.code
                )
            } header: {
                Text("Enter your OTP code here")
                    .font(.callout)
                    .foregroundStyle(.gray)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } footer: {
                HStack {
                    Text("Did not receive the OTP?")
                    
                    if registrationModel.showTimer {
                        Text(timerInterval: registrationModel.codeLifeInterval)
                    } else {
                        Button("RESEND") {
                            Task(operation: registrationModel.resend)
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
                Task(operation: registrationModel.activate)
            }
            .weight(.bold)
            .loadable(registrationModel.loading)
            .tint(.white)
            .animation(.snappy, value: registrationModel.loading)
        }
        .padding()
    }
}

#Preview {
    VerificationView()
        .environmentObject(RegistrationViewModel())
}
