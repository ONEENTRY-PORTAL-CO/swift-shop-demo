//
//  PaymentSheet.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 8/18/24.
//

import Foundation
import StripePaymentSheet
import os.log

import OneEntryShared

@MainActor
extension PaymentSheet {
    static let none = PaymentSheet(paymentIntentClientSecret: "", configuration: .init())
    
    enum StripeError: String, LocalizedError {
        case missingClientSecret = "Missing client secret"
    }
            
    convenience init(session: PaymentSession, configuration: Configuration) throws(StripeError) {
        guard let session = session as? PaymentSession.Intent else { throw .missingClientSecret }
        
        let clientSecret = session.clientSecret
        let logger = Logger(subsystem: "OneEntry Shop", category: "payment")
        
        logger.info("Stripe session client secret: \(clientSecret)")
        
        self.init(paymentIntentClientSecret: clientSecret, configuration: configuration)
    }
}
