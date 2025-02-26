//
//  DeliveryTimeViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 10/29/24.
//

import Foundation
import SwiftyBeaver
import HMToasts

import OneEntryShared
import OneEntryAttributesSets

@MainActor
final class DeliveryTimeViewModel: ObservableObject {
    @Published private(set) var times: [Delivery.Time]?
    
    func fetch() async {
        do {
            let langCode = Locale.selected.identifier
            let attribute = try await AttributesSetsService.shared
                .attribute(setMarker: "order", attributeMarker: "time2", langCode: langCode)
            
            guard case .list(let list) = attribute else { throw NSError(domain: "Unknown attribute type", code: 500) }
            
            times = list.listTitles.compactMap { .init(from: $0) }
        } catch {
            SwiftyBeaver.error(error)
            
            Toast.shared.present(
                title: "Failed to load available delivery times",
                symbol: "clock.badge.xmark",
                tint: .red
            )
        }
    }
}
