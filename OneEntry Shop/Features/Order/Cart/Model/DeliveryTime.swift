//
//  DeliveryDate.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 10/28/24.
//

import Foundation
import OneEntry

extension Delivery {
    struct Time: Identifiable, Hashable {
        var id: String
        var name: String
        var status: Status
        var parent: OneEntryList
    }
}

extension Delivery.Time {
    init?(from item: OneEntryList) {
        let extended = item.extended?.stringValue
        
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
