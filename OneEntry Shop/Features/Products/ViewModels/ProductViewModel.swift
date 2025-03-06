//
//  ProductViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 01.04.2024.
//

import Foundation
import FetchingResult
import os.log
import SwiftUI
import Combine

@preconcurrency import OneEntryShared
import OneEntryCatalog

@MainActor
final class ProductViewModel: ObservableObject {
    @Published var product: any ProductType
    
    @Published private(set) var similar: FetchingResult<Set<AnyProduct>> = .loading
    
    private var cancellable: Set<AnyCancellable> = []
    private let logger = Logger(subsystem: "OneEntry Shop", category: "product")
    
    init(product: any ProductType) {
        self.product = product
        
        $product
            .sink { [weak self] new in
                let old = self?.product as? AnyProduct
                let new = new as? AnyProduct
                let similar = self?.similar.value
                
                if let old, let new, var similar, new != old {
                    similar.remove(new)
                    similar.insert(old)
                    
                    self?.similar = .success(similar)
                }
            }
            .store(in: &cancellable)
    }
    
    func fetch() async {
        do {
            let langCode = Locale.selected.identifier
            let similar = try await CatalogService.shared
                .related(
                    id: Int32(product.id),
                    offset: 0,
                    limit: 30,
                    templateMarker: nil,
                    statusMarker: nil,
                    sortKey: nil,
                    sortOrder: .desc,
                    langCode: langCode
                )
                .items()
                .compactMap { AnyProduct(from: $0) }
            
            withAnimation {
                self.similar = .success(Set(similar))
            }
        } catch {
            logger.error("\(error.localizedDescription)")
            
            withAnimation {
                self.similar = .failure(error)
            }
        }
    }
}

extension ProductViewModel {
    enum FetchingError: String, LocalizedError {
        case coloredBlockNotFound = "Block, not found for grouping products by color"
        
        var errorDescription: String? { rawValue }
    }
}
