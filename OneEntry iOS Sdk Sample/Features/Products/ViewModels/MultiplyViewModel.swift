//
//  MultiplyViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 10/14/24.
//

import Foundation
import SwiftyBeaver
import OneEntry

@MainActor
final class MultiplyViewModel: ObservableObject {
    @Published var set: ProductSet? = nil
    
    func fetch(for product: some ProductType) async {
        do {
            let langCode = Locale.selected.identifier
            let blocks = try await CatalogService.shared.blocks(for: product.id)
            let multiply = blocks.first { $0.templateIdentifier == "together" }
            
            guard let multiply else { throw MultipleError.multiplyBlockNotFound }
            guard let id = multiply.customSettings.condition.ids?.first else { throw MultipleError.setProductIdentifierNotFound }
            
            let set = try await CatalogService.shared.product(with: id, langCode: langCode)
            
            guard let decoded = ProductSet(from: set) else { throw MultipleError.setProductDecodedFailed }
            
            self.set = decoded
            
        } catch let error as MultipleError {
            SwiftyBeaver.debug("Set with parent id: \(product.id): " + error.localizedDescription)
        } catch {
            SwiftyBeaver.error(error.localizedDescription)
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
