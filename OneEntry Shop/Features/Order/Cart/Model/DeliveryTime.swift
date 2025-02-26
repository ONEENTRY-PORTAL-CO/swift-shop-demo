//
//  DeliveryDate.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 10/28/24.
//

import Foundation

@preconcurrency import OneEntryShared

extension Delivery {
    struct Time: Identifiable, Hashable, Sendable {
        var id: String
        var name: String
        var status: Status
        var parent: ListRow
    }
}

extension Delivery.Time {
    init?(from item: ListRow) {
        let extended = try? item.extended?.valueAsString()
        
        guard let extended, let status = Status(rawValue: extended) else { return nil }
        
        self.id = item.value
        self.name = item.title
        self.status = status
        self.parent = item
    }
}

extension Delivery.Time {
    enum Status: String {
        case available = "Available"
        case unavailable = "Unavailable"
    }
}
