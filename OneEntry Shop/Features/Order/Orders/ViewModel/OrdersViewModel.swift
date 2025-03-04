//
//  OrdersViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 8/19/24.
//

import Foundation
import SwiftyBeaver
import HMToasts

@preconcurrency import OneEntryShared
import OneEntryOrders

@MainActor
final class OrdersViewModel: PaginationObject<Order>, ObservableObject {
    override func newPage() async throws -> (total: Int, items: [Order]) {
        let langCode = Locale.selected.identifier
        let result = try await OrdersService.shared
            .all(
                marker: "order",
                offset: Int32(offset),
                limit: Int32(limit),
                langCode: langCode
            )
        
        let orders = result.items().compactMap { Order(from: $0) }
        
        return (Int(result.total), orders)
    }
}
