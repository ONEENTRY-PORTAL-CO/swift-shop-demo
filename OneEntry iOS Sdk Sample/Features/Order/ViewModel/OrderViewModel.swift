//
//  OrderViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 31.07.2024.
//

import Foundation
import SwiftyBeaver
import HMToasts
import OneEntry

@MainActor
final class OrderViewModel: ObservableObject {
    @Published private(set) var cart = Cart()
    @Published private(set) var delivery: Delivery?
}

extension OrderViewModel {
    // MARK: - Working with products
    func addProduct(_ product: Product) {
        cart[product] += 1
    }
    
    func removeProduct(_ product: Product) {
        cart[product] -= 1
    }
    
    func removeAll(_ product: Product) {
        cart[product] = 0
    }
    
    // MARK: - Delivery
    func fetchDeliveryDetails() async {
        do {
            /*
             MARK: OneEntry does not offer a delivery module.
             To get out of this situation, we added delivery to the product catalog.
             Let's use a filter, we will find it by SKU and convert it to a Swift model
             */
            let products = try await CatalogService.shared.products(page: "shared", langCode: "en_US") {
                OneEntryFilter(
                    attributeMarker: "sku",
                    conditionMarker: .eq,
                    conditionValue: "sh.dv"
                )
            }
            let product = products.items.first
            
            guard let product, let delivery = Delivery(from: product) else { throw OrderError.deliveryDetailsError }
            
            self.delivery = delivery            
        } catch {
            SwiftyBeaver.error(error)
            Toast.shared.present(
                title: "Delivery information could not be uploaded",
                symbol: "truck.box",
                tint: .red
            )
        }
    }
}

extension OrderViewModel {
    enum OrderError: String, LocalizedError {
        case deliveryDetailsError = "Delivery information could not be uploaded"
        
        var errorDescription: String? { rawValue }
    }
}
