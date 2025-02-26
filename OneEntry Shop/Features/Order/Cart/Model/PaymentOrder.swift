//
//  Order.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 8/14/24.
//

import Foundation

struct PaymentOrder: Sendable {
    var date: Date
    var address: String
    var time: Delivery.Time
    var cart: Cart
}
