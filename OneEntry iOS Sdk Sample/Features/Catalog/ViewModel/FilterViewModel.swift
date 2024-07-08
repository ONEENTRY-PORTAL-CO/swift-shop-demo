//
//  FilterViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 12.03.2024.
//

import Foundation
import SwiftyBeaver
import Combine
import OneEntry
import HMToasts
import FetchingResult
import SwiftUI

@MainActor
final class FilterViewModel: ObservableObject {
    @Published var min: Double
    @Published var max: Double
    
    @Published var from: Double
    @Published var to: Double
    
    @Published var color: ProductColor?
    @Published var sticker: Sticker?
        
    @Published private(set) var filter: Filter? = nil
    
    private var cancellable: Set<AnyCancellable> = []
        
    init(from: Double, to: Double) {
        self.from = from
        self.to = to
        self.min = from
        self.max = to
    }
    
    func apply() {
        filter = .init(
            price: .init(
                min: from,
                max: to
            ),
            sticker: sticker,
            color: color
        )
    }
        
    func reset() {
        filter = nil
        color = nil
        sticker = nil
        from = min
        to = max
    }
}
