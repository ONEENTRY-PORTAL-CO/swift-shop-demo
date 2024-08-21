//
//  Order.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 8/18/24.
//

import Foundation
import SwiftUI
import OneEntry

struct Order: Identifiable, Hashable {
    var id: Int
    var status: Status
    var products: [Product]
    var delivery: Date
    var address: String
    var currency: String
    var total: Double
    var createdDate: String
}

extension Order {
    init?(from order: OneEntry.Order) {
        let status = Status(rawValue: order.statusIdentifier)
        let delivery = order.formData.date?.dateValue?.date
        let address = order.formData.address?.stringValue
        let total = Double(order.totalSum)
        
        guard let status, let delivery, let address, let total else { return nil }
        
        self.id = order.id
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
    init(from product: OneEntry.Order.Product) {
        self.id = product.id
        self.title = product.title
        self.price = product.price
        self.sku = product.sku
        self.quantity = product.quantity
        
        if let link = product.previewImage?.first?.downloadLink {
            self.image = .init(string: link)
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
        case processing
        case paid
        case inDelivery = "in-delivery"
        case delivered
        case cancelled
        case failurePayment = "failure-payment"
        case awaitingPayment = "awaiting-payment"
        
        var title: String {
            switch self {
                case .processing:
                    "In Processing"
                case .paid:
                    "Paid"
                case .inDelivery:
                    "In Delivery"
                case .delivered:
                    "Delivered"
                case .cancelled:
                    "Cancelled"
                case .failurePayment:
                    "Failure Payment"
                case .awaitingPayment:
                    "Awaiting Payment"
            }
        }
        
        var color: Color {
            switch self {
                case .paid:
                        .green
                case .inDelivery:
                        .primary
                case .awaitingPayment:
                        .accent
                case .delivered, .processing:
                        .gray
                case .cancelled, .failurePayment:
                        .red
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
