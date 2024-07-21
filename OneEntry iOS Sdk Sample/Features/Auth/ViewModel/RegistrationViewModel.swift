//
//  RegistrationViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 20.07.2024.
//

import Foundation
import SwiftyBeaver
import HMToasts
import OneEntry

@MainActor
final class RegistrationViewModel: ObservableObject {
    @Published var email = ""
    @Published var phone = ""
    @Published var password = ""
    @Published var confirmation = ""
    @Published var name = ""
    @Published var surname = ""
    
    func signUp() async {
        do {
            // TODO: Удалить костыль в Xcode 16 Beta 4
            var email = email
            var phone = phone
            var password = password
            var confirmation = confirmation
            var name = name
            var surname = surname
            
            let user = try await AuthService.shared.signUp(marker: "email", form: "user", langCode: "en_US") {
                AuthDataContainer {
                    AuthData(marker: "login", value: email)
                    AuthData(marker: "email", value: email)
                    AuthData(marker: "phone", value: phone)
                    AuthData(marker: "password", value: password)
                }
                
                FormDataContainer {
                    FormData(marker: "name", value: name)
                    FormData(marker: "surname", value: surname)
                }
                
                NotificationData(
                    email: email,
                    phonePush: "push.token",
                    phoneSMS: phone
                )
            }
        } catch {
            SwiftyBeaver.error(error)
            
            Toast.shared.present(
                title: "Ошибка регистрации",
                symbol: "exclamationmark.shield",
                tint: .red
            )
        }
    }
}
