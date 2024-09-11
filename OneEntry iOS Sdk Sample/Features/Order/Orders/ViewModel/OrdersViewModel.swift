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
final class OrdersViewModel: ObservableObject {
    @Published private(set) var orders: [Order]? = nil
    @Published private(set) var remains = 30
    @Published private(set) var offset: Int = 0
    @Published private(set) var limit: Int = 30
    @Published private(set) var hasMore = true
    
    private var task: Task<Void, Never>?
    
    func fetch() {
        guard hasMore else { return }
        
        task?.cancel()
        task = .init(operation: executeOrdersReceiving)
    }
            
    func refresh() {
        remains = orders?.count ?? 30
        orders = nil
        offset = 0
        limit = 30
        hasMore = true
        
        fetch()
    }
}

private extension OrdersViewModel {
    func executeOrdersReceiving() async {
        do {
            let langCode = Locale.selected.localeCode
            let result = try await OrdersService.shared
                .orders(
                    storage: "delivery",
                    offset: offset,
                    limit: limit,
                    langCode: langCode
                )
            
            guard !Task.isCancelled else { return }
            
            let orders = result.items.compactMap { Order(from: $0) }
                                                
            if self.orders == nil {
                self.orders = orders
            } else {
                self.orders! += orders
            }
            
            let diff = result.total - (self.orders?.count ?? 0)
            
            self.offset += limit
            self.remains = max(0, min(30, diff))
            self.hasMore = remains > 0
            
            if !hasMore {
                throw PaginationError.paginationEnd
            }
            
        } catch PaginationError.paginationEnd {
            SwiftyBeaver.info("Pagination end")
        } catch {
            SwiftyBeaver.error(error)
            
            Toast.shared.present(
                title: error.localizedDescription,
                symbol: "xmark.bin",
                tint: .red
            )
            
            orders = orders ?? []
        }
    }
}
