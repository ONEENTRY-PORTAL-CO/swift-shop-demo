//
//  MultiplyViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 10/14/24.
//

import Foundation
import os.log
import SwiftUI

@preconcurrency import OneEntryShared
import OneEntryCatalog

@MainActor
final class MultiplyViewModel: ObservableObject {
    @Published var set: Swift.Result<ProductSet, Error>? = nil
    
    let logger = Logger(subsystem: "OneEntry Shop", category: "multiply")
    
    func fetch(for product: some ProductType) async {
        do {
            let langCode = Locale.selected.identifier
            let blocks = try await CatalogService.shared.blocks(id: Int32(product.id))
            let multiply = blocks.first { $0.templateIdentifier == "together" }
            
            guard let multiply else { throw MultipleError.multiplyBlockNotFound }
            guard let id = multiply.customSettings?.condition.ids?.first else { throw MultipleError.setProductIdentifierNotFound }
            
            let set = try await CatalogService.shared.product(id: id.int32Value, langCode: langCode)
            
            guard let decoded = ProductSet(from: set) else { throw MultipleError.setProductDecodedFailed }
            
            withAnimation(.default) {
                self.set = .success(decoded)
            }
            
        } catch let error as MultipleError {
            logger.debug("Set with parent id: \(product.id): \(error.localizedDescription)")
            
            withAnimation(.default) {
                self.set = .failure(error)
            }
        } catch {
            logger.error("\(error.localizedDescription)")
            
            withAnimation(.default) {
                self.set = .failure(error)
            }
        }
    }
}

extension MultiplyViewModel {
    enum MultipleError: String, LocalizedError {
        case multiplyBlockNotFound = "Could not find multiply block for product"
        case setProductIdentifierNotFound = "Could not find set product identifier"
        case setProductDecodedFailed = "Could not decode set product response"
        
        var errorDescription: String? { rawValue }
    }
}
