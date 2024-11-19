//
//  DeliveryTimeViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 10/29/24.
//

import Foundation
import OneEntry
import SwiftyBeaver
import HMToasts

@MainActor
final class DeliveryTimeViewModel: ObservableObject {
    @Published private(set) var times: [Delivery.Time]?
    
    func fetch() async {
        do {
            let langCode = Locale.selected.identifier
            let attribute = try await AttributesService.shared
                .attribute(with: "time2", from: "order", langCode: langCode)
            
            times = attribute.listTitles.compactMap { .init(from: $0) }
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
