//
//  SearchViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 14.03.2024.
//

import FetchingResult
import Combine
import SwiftUI
import os.log

@preconcurrency import OneEntryShared
import OneEntryCatalog

@MainActor
final class SearchViewModel: ObservableObject {
    @Published var text = ""
    
    @Published private(set) var result: FetchingResult<[AnyProduct]> = .loading
    
    private var task: Task<Void, Never>? = nil
    private var cancellable: Set<AnyCancellable> = []
    private let logger = Logger(subsystem: "OneEntry Shop", category: "search")
    
    init() {
        $text
            .dropFirst()
            .debounce(for: 0.8, scheduler: RunLoop.main)
            .removeDuplicates()
            .receive(on: RunLoop.main)
            .sink { [weak self] text in
                self?.executeSearch(text)
            }
            .store(in: &cancellable)
    }
    
    private func executeSearch(_ text: String) {
        task?.cancel()
        result = .loading
        
        task = Task {
            await search(text)
            
            if Task.isCancelled {
                result = .loading
            }
        }
    }
            
    private func search(_ text: String) async {
        do {
            let langCode = Locale.selected.identifier
            let result = try await CatalogService.shared
                .quickSearch(name: text, url: nil, langCode: langCode)
            
            let products = try await processSearching(result)
            
            withAnimation {
                self.result = .success(products)
            }
                        
        } catch {
            logger.error("\(error)")
            
            withAnimation {
                result = .failure(error)
            }
        }
    }
    
    nonisolated private func processSearching(_ results: [SearchProduct]) async throws -> [AnyProduct] {
        let langCode = Locale.selected.identifier
        
        let products: [AnyProduct] = await withTaskGroup(of: AnyProduct?.self) { group in
            for result in results {
                let id = result.id
                
                group.addTask {
                    let product = try? await CatalogService.shared
                        .product(id: id, langCode: langCode)
                    
                    guard let product else { return nil }
                    
                    return AnyProduct(from: product)
                }
            }
            
            var result: [AnyProduct] = []
            for await product in group {
                if let product {
                    result.append(product)
                }
            }
                                                                            
            return result
        }
        
        guard !products.isEmpty else { throw Error.nothingWasFound }
        
        return products
    }
}

extension SearchViewModel {
    enum Error: LocalizedError {
        case nothingWasFound
        
        var errorDescription: String? {
            "Sorry, we couldn't find anything for your request 😥"
        }
    }
}
