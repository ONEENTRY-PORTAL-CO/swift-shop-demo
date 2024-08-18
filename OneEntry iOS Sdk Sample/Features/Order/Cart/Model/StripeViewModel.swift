//
//  StripeViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 8/14/24.
//

import Foundation
import OneEntry
import SwiftyBeaver
import SwiftUI
import HMToasts
import StripePaymentSheet

@MainActor
final class StripeViewModel: ObservableObject {
    @Published var showPaymentSheet = false
    
    @Published private(set) var loading = false
    @Published private(set) var paymentSheet: PaymentSheet = .none
    
    func processPaymentResult(_ result: PaymentSheetResult) {
        var title: String
        var symbol: String
        var tint: Color
        var feedbackType: UINotificationFeedbackGenerator.FeedbackType
        
        switch result {
            case .completed:
                title = "Successful payment"
                symbol = "checkmark.seal.text.page.rtl"
                tint = .green
                feedbackType = .success
                
                NotificationCenter.default.post(
                    name: Self.successPaymentNotification,
                    object: nil
                )
                
            case .canceled:
                title = "Payment cancelled"
                symbol = "creditcard.trianglebadge.exclamationmark"
                tint = .yellow
                feedbackType = .warning
                
            case .failed(let error):
                title = error.localizedDescription
                symbol = "creditcard.trianglebadge.exclamationmark"
                tint = .red
                feedbackType = .error
        }
        
        Toast.shared.present(
            title: title,
            symbol: symbol,
            tint: tint
        )
        
        let feedback = UINotificationFeedbackGenerator()
        feedback.notificationOccurred(feedbackType)
        
        showPaymentSheet = false
    }
    
    func generateIntent(for order: Order) async {
        loading = true
        
        do {
            async let session = createPaymentSession(for: order)
            
            var configuration = PaymentSheet.Configuration()
            configuration.merchantDisplayName = "OneEntry"
            configuration.primaryButtonColor = .accent
            configuration.applePay = .init(
                merchantId: "merchant.hummel.oneentry",
                merchantCountryCode: "US"
            )
                        
            STPAPIClient.shared.publishableKey = "pk_test_51PnfcKPKdJ9kv8TKGj6gDTEu0DIESE2mf28Tp0gzcDRfeccX7ni9CKgKqKS3WMPe3hxwMbsKLlnjTfNMGtl8gKzC00UVRirJku"
            
            paymentSheet = try await .init(session: session, configuration: configuration)
            showPaymentSheet = true
            
        } catch {
            SwiftyBeaver.error("Failed to generate Stripe intent: \(error)")
            
            Toast.shared.present(
                title: "Failed to generate Stripe intent",
                symbol: "bitcoinsign.bank.building",
                tint: .red
            )
        }
        
        loading = false
    }
}

extension StripeViewModel {
    static let successPaymentNotification = Notification.Name("StripeViewModel.successPaymentNotification")
}

private extension StripeViewModel {
    func createPaymentSession(for order: Order) async throws -> PaymentSession {
        async let order = OrdersService.shared
            .create(
                storage: "delivery",
                form: "delivery",
                payment: "stripe",
                status: "processing",
                langCode: "en_US") {
                    FormDataContainer {
                        FormData(marker: "address", value: order.address)
                        FormData(type: \.dateTime, marker: "date", value: .init(order.date))
                    }
                    
                    ProductsContainer {
                        for (product, quantity) in order.cart {
                            OrderProduct(id: product.id, quantity: quantity)
                        }
                    }
                }
        
        return try await PaymentService.shared
            .createSession(order: order.id, type: .intent)
    }
}
