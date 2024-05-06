//
//  CatalogReceiver.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.05.2024.
//

import Foundation
import FetchingResult
import SwiftyBeaver
import OneEntry

final class FilterReceiver {
    @Published private(set) var colors: FetchingResult<[ProductColor]> = .loading
    @Published private(set) var stickers: FetchingResult<[Sticker]> = .loading    
    
    func fetch() async {
        async let colors: () = fetchColors()
        async let stickers: () = fetchStickers()
        
        _ = await (colors, stickers)
    }
    
    func fetchColors() async {
        do {
            let colors = try await AttributesService.shared
                .attribute(with: "color", from: "product", langCode: "en_US")
                .listTitles
                .compactMap { ProductColor(from: $0) }
            
            self.colors = .success(colors)
        } catch {
            SwiftyBeaver.error(error)
            
            colors = .failure(error)
        }
    }
    
    func fetchStickers() async {
        do {
            let stickers = try await AttributesService.shared
                .attribute(with: "sticker", from: "product", langCode: "en_US")
                .listTitles
                .compactMap { Sticker(from: $0) }
            
            self.stickers = .success(stickers)
        } catch {
            SwiftyBeaver.error(error)
            
            stickers = .failure(error)
        }
    }
}
