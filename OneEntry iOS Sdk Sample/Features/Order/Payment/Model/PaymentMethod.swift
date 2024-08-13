//
//  PaymentMethod.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 8/13/24.
//

import Foundation
import SwiftUI

struct PaymentMethod: Identifiable, Sendable {
    var id = UUID()
    var name: String
    var image: Image
}

extension PaymentMethod {
    static let apple = PaymentMethod(name: "Apple Pay", image: Image("payment.apple"))
}
