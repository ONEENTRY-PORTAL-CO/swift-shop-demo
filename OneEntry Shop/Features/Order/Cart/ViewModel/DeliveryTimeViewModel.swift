//
//  DeliveryTimeViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 10/29/24.
//

import Foundation
import os.log
import HMToasts

import OneEntryShared
import OneEntryAttributesSets

@MainActor
final class DeliveryTimeViewModel: ObservableObject {
    @Published private(set) var times: [Delivery.Time]?
    
    let logger = Logger(subsystem: "OneEntry Shop", category: "delivery")
    
    func fetch() async {
        do {
            let langCode = Locale.selected.identifier
            let attribute = try await AttributesSetsService.shared
                .attribute(setMarker: "order", attributeMarker: "shipping_interval", langCode: langCode)
            
            guard case .timeInterval(let intervalAttribute) = attribute else { throw NSError(domain: "Unknown attribute type", code: 500) }
            
            let intervals = intervalAttribute.value.flatMap { $0.values }
            let timeIntervals = intervals.flatMap { $0.times }
            
            times = timeIntervals.compactMap { .init(from: $0) }
        } catch {
            logger.error("\(error.localizedDescription)")
            
            Toast.shared.present(
                title: "Failed to load available delivery times",
                symbol: "clock.badge.xmark",
                tint: .red
            )
        }
    }
}
