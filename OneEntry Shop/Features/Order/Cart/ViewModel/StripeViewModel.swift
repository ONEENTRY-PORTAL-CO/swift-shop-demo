//
//  StripeViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 8/14/24.
//

import Foundation
import os.log
import SwiftUI
import HMToasts

@preconcurrency import OneEntryShared
@preconcurrency import StripePaymentSheet

import OneEntryOrders
import OneEntryForm
import OneEntryAuth
import OneEntryAttribute

@MainActor
final class StripeViewModel: ObservableObject {
    @Published var showPaymentSheet = false
    
    @Published private(set) var loading = false
    @Published private(set) var paymentSheet: PaymentSheet = .none
    
    let logger = Logger(subsystem: "OneEntry Shop", category: "payment")
    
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
                logger.error("\(error.localizedDescription)")
                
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
            let calendar = Calendar(identifier: .iso8601)
            let components: Set<Calendar.Component> = [.day, .month, .year]
            
            var _startComponents = calendar.dateComponents(components, from: .now)
            _startComponents.hour = details.time.startComponent.hour
            _startComponents.minute = details.time.startComponent.minute
            
            var _endComponents = calendar.dateComponents(components, from: details.date)
            _endComponents.hour = details.time.startComponent.hour
            _endComponents.minute = details.time.startComponent.minute
            
            let startComponents = _startComponents
            let endComponents = _endComponents
            
            let details = try await OrdersService.shared
                .create(
                    marker: "order",
                    formIdentifier: "order",
                    paymentAccountIdentifier: "stripe",
                    langCode: langCode,
                    perform: {
                        FormDataContainer {
                            Locale("en_US") {
                                FormData(marker: "order_address", attribute: .init(string: details.address))
                                FormData(
                                    marker: "shipping_interval",
                                    attribute: .init(
                                        start: startComponents,
                                        end: endComponents
                                    )
                                )
                            }
                        }
                        
                        ProductsContainer {
                            for (product, quantity) in details.cart {
                                OrderProduct(id: Int32(product.id), quantity: Int32(quantity))
                            }
                        }
                    }
                )
            
            await pay(order: Int(details.id))
            
        } catch {
            logger.error("Failed to generate Stripe intent: \(error)")
            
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
            async let account = PaymentsService.shared.connected()
            async let session = PaymentsService.shared
                .purchase(orderId: Int32(id), type: .intent, automaticTaxEnabled: false)
            
            var configuration = PaymentSheet.Configuration()
            configuration.merchantDisplayName = "OneEntry"
            configuration.primaryButtonColor = .accent            
                        
            StripeAPI.defaultPublishableKey = try await account.stripePublishableKey
            STPAPIClient.shared.stripeAccount = try await account.stripeAccountId
            
            paymentSheet = try await .init(session: session, configuration: configuration)
            showPaymentSheet = true
            
        } catch {
            logger.error("Failed to generate Stripe intent: \(error)")
            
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
