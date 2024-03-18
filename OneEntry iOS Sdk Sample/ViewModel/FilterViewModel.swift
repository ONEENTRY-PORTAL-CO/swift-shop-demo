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
import FetchingResult

final class FilterViewModel: ObservableObject {
    @Published var minPrice: Double
    @Published var maxPrice: Double
    
    @Published var from: Double = .zero
    @Published var to: Double = .zero
    
    @Published var selectedColor: ProductColor? = nil
    
    @Published private(set) var result: FetchingResult<[Product]> = .success([])
    
    let formatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter
    }()
    
    private var cancellable: Set<AnyCancellable> = []
    
    init(min: Double, max: Double) {
        self.minPrice = min
        self.maxPrice = max
        
        $minPrice
            .receive(on: RunLoop.main)
            .removeDuplicates()
            .assign(to: \.from, on: self)
            .store(in: &cancellable)
        
        $maxPrice
            .receive(on: RunLoop.main)
            .removeDuplicates()
            .assign(to: \.to, on: self)
            .store(in: &cancellable)
    }
        
    @MainActor
    func apply(callback:(() -> Void)? = nil) async {
        do {
            result = .loading
                                                            
            async let products = OneEntryProducts
                .shared
                .filterProducts(langCode: "en_US") {
                    if from == minPrice {
                        OneEntryFilter(attributeMarker: "price", conditionMarker: .mth, conditionValue: from, pageId: 0)
                    }
                    
                    if to == maxPrice {
                        OneEntryFilter(attributeMarker: "price", conditionMarker: .lth, conditionValue: to, pageId: 0)
                    }
                    
                    if let selectedColor {
                        OneEntryFilter(attributeMarker: "color", conditionMarker: .in, conditionValue: selectedColor, pageId: 0)
                    }
                }
                .items
                .compactMap { Product(from: $0) }
            
            result = try await .success(products)
            
            callback?()
        } catch {
            SwiftyBeaver.error(error)
            
            result = .failure(error)
        }
    }
    
    func reset() {
        result = .success([])
        selectedColor = nil
        from = minPrice
        to = maxPrice
    }
}
