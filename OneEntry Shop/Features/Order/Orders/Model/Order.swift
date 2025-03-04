//
//  Order.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 8/18/24.
//

import Foundation
import SwiftUI

import OneEntryShared

struct Order: Identifiable, Hashable {
    var id: Int
    var status: Status
    var products: [Product]
    var delivery: Foundation.Date
    var address: String
    var currency: String
    var total: Double
    var createdDate: String
}

extension Order {
    init?(from order: OneEntryShared.Order) {
        let status = Status(rawValue: order.statusIdentifier)
        let delivery = try? order.formData
            .first { $0.marker == "date" }?
            .valueAsFoundationDate()
        
        let address = try? order.formData
            .first { $0.marker == "order_address" }?
            .valueAsString()
            
        let total = Double(order.totalSum)
        
        guard let status, let delivery, let address, let total else { return nil }
        
        self.id = Int(order.id)
        self.status = status
        self.products = order.products.map { .init(from: $0) }
        self.delivery = delivery
        self.address = address
        self.currency = order.currency
        self.total = total
        self.createdDate = order.createdDate
    }
}

extension Order.Product {
    init(from product: OneEntryShared.Order.Product) {
        self.id = Int(product.id)
        self.title = product.title
        self.price = product.price
        self.sku = product.sku
        self.quantity = Int(product.quantity)
        
        if let link = product.previewImage?.first?.downloadLink {
            self.image = URL(string: link)
        }
    }
}

extension Order {
    struct Product: Identifiable, Hashable {
        var id: Int
        var title: String
        var sku: String?
        var quantity: Int
        var price: Double
        var image: URL?
    }
    
    enum Status: String, Hashable {
        case created
        case paid
        case expired
        case canceled
        
        var title: String {
            switch self {
                case .created:
                    "Created"
                case .paid:
                    "Paid"
                case .expired:
                    "Expired"
                case .canceled:
                    "Canceled"
            }
        }
        
        var color: Color {
            switch self {
                case .created:
                        .primary
                case .paid:
                        .green
                case .expired:
                        .red
                case .canceled:
                        .orange
            }
        }
    }
}

// MARK: - Placeholders
#if DEBUG
extension Order {
    static let paid = Order(
        id: 1,
        status: .paid,
        products: [.ninja],
        delivery: Date(),
        address: "",
        currency: "USD",
        total: 12,
        createdDate: "10.01.2003"
    )
}

extension Order.Product {
    static let ninja = Self(
        id: 0,
        title: "Ninja",
        sku: "st0101",
        quantity: 2,
        price: 6,
        image: .init(string: "https://sdk-sample.oneentry.cloud/cloud-static/files/project/page/8/image/ninja.black.png")
    )
}
#endif
