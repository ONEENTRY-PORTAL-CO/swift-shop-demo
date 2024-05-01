//
//  CatalogReceiver.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import Foundation
import SwiftyBeaver
import OneEntry
import FetchingResult

@MainActor
final class CatalogReceiver {
    @Published private(set) var categories: FetchingResult<[Category]> = .loading
    
    func fetch() async {
        do {
            let categories = try await PagesService.shared
                .children(for: "catalog", langCode: "en_US")
                .compactMap { Category(from: $0) }
            
            self.categories = .success(categories)
            
        } catch {
            SwiftyBeaver.error(error)
            
            self.categories = .failure(error)
        }
    }
}
