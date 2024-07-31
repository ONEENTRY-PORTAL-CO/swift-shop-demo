//
//  OrderViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 31.07.2024.
//

import Foundation

@MainActor
final class OrderViewModel: ObservableObject {
    @Published private(set) var cart = Cart()
}

// MARK: - Working with products
extension OrderViewModel {
    func addProduct(_ product: Product) {
        cart[product] += 1
    }
    
    func removeProduct(_ product: Product) {
        cart[product] -= 1
    }
    
    func removeAll(_ product: Product) {
        cart[product] = 0
    }
}
