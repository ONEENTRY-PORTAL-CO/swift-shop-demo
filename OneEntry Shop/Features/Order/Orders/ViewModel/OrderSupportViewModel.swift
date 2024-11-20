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
final class OrderSupportViewModel: SupportViewModel {
    @Published var order: Order
    
    override var formMarker: String { "order-support" }
    
    init(_ order: Order, user: User) {
        self.order = order
        
        super.init(
            email: user.email,
            name: user.name
        )
    }
}
