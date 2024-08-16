//
//  PaymentSheetRepresentable.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 8/16/24.
//

import SwiftUI
import StripePaymentSheet

extension View {
    @ViewBuilder
    func paymentSheet(present: Binding<Bool>, intent: StripeIntent?) -> some View {
        self
            .background(PaymentSheetRepresentable(present: present, intent: intent))
    }
}

struct PaymentSheetRepresentable: UIViewControllerRepresentable {
    @Binding var present: Bool
    var intent: StripeIntent?
    
    func makeUIViewController(context: Context) -> UIViewController { .init() }
    
    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {
        let isPresenting = uiViewController.presentedViewController != nil
        
        guard let intent, !isPresenting else { return }
        
        if present {
            // TODO: Разобраться, какой ключ использовать: OneEntry или Stripe
//            STPAPIClient.shared.publishableKey = intent.publishedKey
            STPAPIClient.shared.publishableKey = "pk_test_51PnfcKPKdJ9kv8TKGj6gDTEu0DIESE2mf28Tp0gzcDRfeccX7ni9CKgKqKS3WMPe3hxwMbsKLlnjTfNMGtl8gKzC00UVRirJku"
            
            var configuration = PaymentSheet.Configuration()
            configuration.merchantDisplayName = "OneEntry"
            configuration.primaryButtonColor = .accent
            configuration.applePay = .init(
                merchantId: "merchant.hummel.oneentry",
                merchantCountryCode: "US"
            )
            
            let paymentSheet = PaymentSheet(
                paymentIntentClientSecret: intent.clientSecret,
                configuration: configuration
            )
            
            paymentSheet.present(from: uiViewController) { result in
                print(result)
            }
        } else {
            uiViewController.dismiss(animated: true)
        }
    }
}
