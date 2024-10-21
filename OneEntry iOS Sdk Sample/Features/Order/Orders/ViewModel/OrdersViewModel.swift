//
//  OrdersViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 8/19/24.
//

import Foundation
import SwiftyBeaver
import OneEntry
import HMToasts

@MainActor
final class OrdersViewModel: PaginationObject<Order>, ObservableObject {
    override func newPage() async throws -> (total: Int, items: [Order]) {
        let langCode = Locale.selected.identifier
        let result = try await OrdersService.shared
            .orders(
                storage: "order",
                offset: offset,
                limit: limit,
                langCode: langCode
            )
        
        let orders = result.items.compactMap { Order(from: $0) }
        
        return (result.total, orders)
    }
}
