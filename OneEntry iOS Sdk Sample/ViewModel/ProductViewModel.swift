//
//  ProductViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 01.04.2024.
//

import Foundation
import FetchingResult
import SwiftyBeaver
import OneEntry
import SwiftUI

@MainActor
final class ProductViewModel: ObservableObject {
    @Published var product: any ProductType
    
    @Published private(set) var similar: FetchingResult<[Product]> = .loading
//    @Published private(set) var set: FetchingResult<One> = .loading
    @Published private(set) var featured: FetchingResult<[Product]> = .loading
    
    init(product: any ProductType) {
        self.product = product
    }
    
    func fetchSimilar() async {
        do {
            let blocks = try await CatalogService.shared
                .blocks(for: product.id)
            
            let colored = blocks.first(where: { $0.identifier.contains("colored_block") })
            
            guard let colored else { throw FetchingError.blockNotFound }
            
            let similar = try await BlocksService.shared
                .similarProducts(colored.identifier, langCode: "en_US")
                .items
                .compactMap { Product(from: $0) }
            
            withAnimation {
                self.similar = .success(similar)
            }
        } catch {
            SwiftyBeaver.error(error)
            
            withAnimation {
                self.similar = .failure(error)
            }
        }
    }
    
    func fetchFeatured() async {
        do {
            
        } catch {
            SwiftyBeaver.error(error)
        }
    }
}

extension ProductViewModel {
    enum FetchingError: String, LocalizedError {
        case blockNotFound = "The requested block could not be found"
        
        var errorDescription: String? { rawValue }
    }
}
