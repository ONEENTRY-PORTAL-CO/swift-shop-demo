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
        var id: String { start + end }
        var startComponent: DateComponents
        var endComponents: DateComponents
    }
}

extension Delivery.Time {
    var start: String {
        guard let hours = startComponent.hour, let minutes = startComponent.minute else { return "" }
        
        return "\(hours):\(minutes)"
    }
    
    var end: String {
        guard let hours = startComponent.hour, let minutes = startComponent.minute else { return "" }
        
        return "\(hours):\(minutes)"
    }
    
    init?(from time: [DateComponents]) {
        let start = time.first
        let end = time.last
        
        guard let start, let end else { return nil }
        
        self.startComponent = start
        self.endComponents = end
    }
}

extension Delivery.Time {
    enum Status: String {
        case available = "Available"
        case unavailable = "Unavailable"
    }
}
