//
//  SortViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 08.03.2024.
//

import Foundation
import SwiftUI

final class ProductsProcessViewModel: ObservableObject {
    @Published var sort: SortDirection?
    @Published var category: Category?
}

extension ProductsProcessViewModel {
    enum SortDirection: CaseIterable {
        case bestSeller
        case dayOffer
        case newArrivals
        case promotions
        case priceLow
        case priceHight
        
        @ViewBuilder
        var label: some View {
            switch self {
                case .bestSeller:
                    Text("Best Sellers")
                case .dayOffer:
                    Text("Оffer of the day")
                case .newArrivals:
                    Text("New Arrivals")
                case .promotions:
                    Text("Promotions")
                case .priceLow:
                    Text("Price: Low to High")
                case .priceHight:
                    Text("Price: High to Low")
            }
        }
        
        var direction: (Product, Product) -> Bool {
            return { left, right in
                switch self {
                    case .newArrivals:
                        left.sticker?.value == .newArrivals
                    case .bestSeller:
                        left.sticker?.value == .bestSeller
                    case .promotions:
                        left.sticker?.value == .promotion
                    case .dayOffer:
                        left.sticker?.value == .dayOffer
                    case .priceLow:
                        left.price < right.price
                    case .priceHight:
                        left.price > right.price
                }
            }
        }
    }
}
