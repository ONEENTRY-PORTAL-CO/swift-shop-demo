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

@MainActor
final class StripeViewModel: ObservableObject {
    @Published var showPaymentSheet = false
    
    @Published private(set) var loading = false
    @Published private(set) var intent: StripeIntent?
    
    func generateIntent(for order: Order) async {
        loading = true
        
        do {
            async let session = createPaymentSession(for: order)
            async let connected = PaymentService.shared.connected
            
            intent = try await .init(
                connected: connected,
                session: session
            )
            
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
