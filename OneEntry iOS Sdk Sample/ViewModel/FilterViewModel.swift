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

final class FilterViewModel: ObservableObject {
    @Published var minPrice: Double
    @Published var maxPrice: Double
    
    @Published var from: Double = .zero
    @Published var to: Double = .zero
    
    @Published var selectedColor: ProductsColor? = nil
        
    @Published private(set) var active = false
    @Published private(set) var result: FetchingResult<[Product]> = .success([])
    
    let sortModel: ProductsProcessViewModel
    let formatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter
    }()
    
    private var cancellable: Set<AnyCancellable> = []
    
    init(min: Double, max: Double, sortModel: ProductsProcessViewModel) {
        self.minPrice = min
        self.maxPrice = max
        self.sortModel = sortModel
        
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
            
            let urls: [String] = if let url = sortModel.category?.url {
                [ url ]
            } else {
                []
            }
                                                            
            let products = try await CatalogService
                .shared
                .filterProducts(langCode: "en_US") {
                    OneEntryFilter(attributeMarker: "price", conditionMarker: .mth, conditionValue: from, pageUrl: urls)
                    OneEntryFilter(attributeMarker: "price", conditionMarker: .lth, conditionValue: to, pageUrl: urls)
                    
                    if let selectedColor {
                        OneEntryFilter(attributeMarker: "color", conditionMarker: .in, conditionValue: selectedColor, pageUrl: urls)
                    }
                }
                .items
                .compactMap { Product(from: $0) }
            
            guard !products.isEmpty else { throw FilterError.nothingWasFound }
            
            DispatchQueue.main.async {
                self.result = .success(products)
                self.active = true
                
                callback?()
            }
        } catch let error as FilterError where error == .nothingWasFound {
            result = .failure(error)
            
            Toast.shared.present(timing: .long) {
                ToastView.warning(error.localizedDescription)
                    .padding()
            }
            
            let feedback = UINotificationFeedbackGenerator()
            feedback.notificationOccurred(.warning)
        } catch {
            SwiftyBeaver.error(error)
            result = .failure(error)
            
            Toast.shared.present(timing: .long) {
                ToastView.failure(error.localizedDescription)
                    .padding()
            }
            
            let feedback = UINotificationFeedbackGenerator()
            feedback.notificationOccurred(.error)
        }
    }
    
    func reset() {
        result = .success([])
        active = false
        selectedColor = nil
        from = minPrice
        to = maxPrice
    }
}
