//
//  StripeIntent.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 8/14/24.
//

import Foundation
import OneEntry
import SwiftyBeaver

struct StripeIntent: Identifiable {
    var id: String
    var publishedKey: String
    var clientSecret: String
}

extension StripeIntent {
    enum StripeError: String, LocalizedError {
        case missingClientSecret = "Missing client secret"
    }
            
    init(connected: PaymentsConnected, session: PaymentSession) throws(StripeError) {
        guard let clientSecret = session.clientSecret else { throw .missingClientSecret }
        
        SwiftyBeaver.info("Stripe account identifier: \(connected.stripeAccountId)")
        SwiftyBeaver.info("Stripe account published key: \(connected.stripePublishableKey)")
        SwiftyBeaver.info("Stripe session client secret: \(clientSecret)")
        
        self.id = connected.stripeAccountId
        self.publishedKey = connected.stripePublishableKey
        self.clientSecret = clientSecret
    }
}
