//
//  CatalogReceiver.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.05.2024.
//

import Foundation
import FetchingResult
import os.log

@preconcurrency import OneEntryShared
import OneEntryCatalog
import OneEntryAttributesSets

@MainActor
final class FilterReceiver {
    @Published private(set) var colors: FetchingResult<[ProductColor]> = .loading
    @Published private(set) var stickers: FetchingResult<[Sticker]> = .loading    
    @Published private(set) var config: FetchingResult<CatalogConfig> = .loading
    
    let logger = Logger(subsystem: "OneEntry Shop", category: "filters")
    
    func fetch() async {
        async let colors: () = fetchColors()
        async let stickers: () = fetchStickers()
        async let config: () = fetchCatalogConfig()
        
        _ = await (colors, stickers, config)
    }
    
    func fetchColors() async {
        do {
            let langCode = Locale.selected.identifier
            let attribute = try await AttributesSetsService.shared
                .attribute(setMarker: "product", attributeMarker: "color", langCode: langCode)
            
            guard case .list(let list) = attribute else { return }
            
            let colors = list.listTitles
                .compactMap { ProductColor(from: $0) }
            
            self.colors = .success(colors)
        } catch {
            logger.error("\(error.localizedDescription)")
            
            colors = .failure(error)
        }
    }
    
    func fetchStickers() async {
        do {
            let langCode = Locale.selected.identifier
            let attribute = try await AttributesSetsService.shared
                .attribute(setMarker: "product", attributeMarker: "stickers", langCode: langCode)
            
            guard case .list(let list) = attribute else { return }
            
            let stickers = list.listTitles
                .compactMap { Sticker(from: $0) }
            
            self.stickers = .success(stickers)
        } catch {
            logger.error("\(error.localizedDescription)")
            
            stickers = .failure(error)
        }
    }
    
    func fetchCatalogConfig() async {
        do {
            let langCode = Locale.selected.identifier
            
            async let min = CatalogService.shared
                .all(sortKey: "price", sortOrder: .asc, langCode: langCode)
                .items()
                .compactMap(\.price)
                .first
            
            async let max = CatalogService.shared
                .all(sortKey: "price", sortOrder: .desc, langCode: langCode)
                .items()
                .compactMap(\.price)
                .first
            
            guard
                let min = try await min?.doubleValue,
                let max = try await max?.doubleValue
            else {
                throw FetchingError.minOrMaxPriceNotFound
            }
            
            config = .success(.init(minPrice: min, maxPrice: max))
            
        } catch {
            logger.error("\(error.localizedDescription)")
            
            config = .failure(error)
        }
    }
}

extension FilterReceiver {
    enum FetchingError: String, LocalizedError {
        case minOrMaxPriceNotFound = "This error occurs if there is no minimum and maximum price in the catalog. This functionality is necessary for the filter to work"
        
        var errorDescription: String? { rawValue }
    }
}
