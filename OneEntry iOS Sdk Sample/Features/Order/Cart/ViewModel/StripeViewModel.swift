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
                SwiftyBeaver.error(error)
                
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
    
    func generateOrderAndPay(from details: PaymentOrder) async {
        loading = true
        
        do {
            let langCode = Locale.selected.identifier
            let details = try await OrdersService.shared
                .create(
                    storage: "order",
                    form: "order",
                    payment: "stripe",
                    langCode: langCode
                ) {
                    FormDataContainer {
                        FormData(marker: "order_address", value: details.address)
                        FormData(type: \.date, marker: "date", value: .init(details.date))
                        FormData(type: \.list, marker: "time2", value: [details.time.parent])
                    }
                    
                    ProductsContainer {
                        for (product, quantity) in details.cart {
                            OrderProduct(id: product.id, quantity: quantity)
                        }
                    }
                }
            
            await pay(order: details.id)
            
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
    
    func pay(order id: Int) async {
        do {
            let session = try await PaymentService.shared
                .createSession(order: id, type: .intent)
            
            var configuration = PaymentSheet.Configuration()
            configuration.merchantDisplayName = "OneEntry"
            configuration.primaryButtonColor = .accent
            configuration.applePay = .init(
                merchantId: "merchant.oneentry.shop.swift",
                merchantCountryCode: "US"
            )
                        
            STPAPIClient.shared.publishableKey = "pk_test_51PU1hcPCH7Fa82Xy6ONJDBFS1uhYj4mboQ9zobxPHfPUJnmEUDNCA1N8WiInr8SaDo250xNnSWkR3tIenRsEkXFx00lwLxnCnY"
            
            paymentSheet = try .init(session: session, configuration: configuration)
            showPaymentSheet = true
            
        } catch {
            SwiftyBeaver.error("Failed to generate Stripe intent: \(error)")
            
            Toast.shared.present(
                title: "Failed to generate Stripe intent",
                symbol: "bitcoinsign.bank.building",
                tint: .red
            )
        }
    }
}

extension StripeViewModel {
    static let successPaymentNotification = Notification.Name("StripeViewModel.successPaymentNotification")
}
