//
//  OrderSupportViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 8/30/24.
//

import Foundation
import SwiftyBeaver
import OneEntry
import HMToasts
import SwiftUI
import Combine

@MainActor
final class OrderSupportViewModel: ObservableObject {
    @Published var order: Order
    @Published var email: String
    @Published var name: String
    @Published var surname: String
    @Published var title: String
    @Published var body: String
    
    @Published private(set) var isValid = false
    @Published private(set) var loading = false
    
    @Published private(set) var emailError: String?
    @Published private(set) var nameError: String?
    @Published private(set) var surnameError: String?
    @Published private(set) var titleError: String?
    @Published private(set) var bodyError: String?
    
    var validators: [Published<String?>.Publisher] {
        [
            $emailError,
            $nameError,
            $surnameError,
            $titleError,
            $bodyError
        ]
    }
    
    init(_ order: Order, user: User) {
        self.order = order
        self.email = user.email
        self.name = user.name
        self.surname = user.surname
        self.title = "Order Support for #\(order.id)"
        self.body = ""
        
        validators
            .combine()
            .map { array in
                array.allSatisfy { $0 == nil }
            }
            .dropFirst()
            .assign(to: &$isValid)
        
        $email
            .emailValidatorPublisher
            .dropFirst()
            .map(\.?.rawValue)
            .assign(to: &$emailError)
        
        $name
            .nameValidatorPublisher
            .dropFirst()
            .map(\.?.rawValue)
            .assign(to: &$nameError)
        
        $surname
            .surnameValidatorPublisher
            .dropFirst()
            .map(\.?.rawValue)
            .assign(to: &$surnameError)
        
        $title
            .textValidatorPublisher
            .dropFirst()
            .map(\.?.rawValue)
            .assign(to: &$titleError)
        
        $body
            .textValidatorPublisher
            .dropFirst()
            .map(\.?.rawValue)
            .assign(to: &$bodyError)
    }
    
    func submit() async {
        let feedback = UINotificationFeedbackGenerator()
        
        loading = true
        
        do {
            try await FormsService.shared.sendData(
                with: "order-support",
                locale: "en_US"
            ) {
                FormData(type: \.integer, marker: "order-id", value: "\(order.id)")
                FormData(marker: "title", value: title)
                FormData(marker: "body", value: body)
                FormData(marker: "email", value: email)
                FormData(marker: "name", value: name)
                FormData(marker: "surname", value: surname)
            }
            
            Toast.shared.present(
                title: "Successfully submitted order support",
                symbol: "person.badge.shield.checkmark",
                tint: .green
            )
            
            feedback.notificationOccurred(.success)
        } catch {
            SwiftyBeaver.error(error)
            
            Toast.shared.present(
                title: "Failure to submit order support",
                symbol: "person.badge.shield.exclamationmark",
                tint: .red
            )
            
            feedback.notificationOccurred(.error)
        }
        
        loading = false
    }
}
