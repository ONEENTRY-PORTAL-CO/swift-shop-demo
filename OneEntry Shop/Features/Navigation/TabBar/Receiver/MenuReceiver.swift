//
//  MenuReceiver.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 11/4/24.
//

import Foundation
import FetchingResult
import os.log
import Combine

@preconcurrency import OneEntryShared

@MainActor
final class MenuReceiver {
    @Published private(set) var labels: FetchingResult<[String : MenuLabel]> = .loading
    
    let logger = Logger(subsystem: "OneEntry Shop", category: "menu")
    
    func fetch() async {
        do {
            let langCode = Locale.selected.identifier
                                    
            let menu = try await MenusService.shared.menu(marker: "main", hierarchical: true, langCode: langCode)
            let mapped: [(String, MenuLabel)] = menu.pages.compactMap { page in
                let label = MenuLabel(from: page, langCode: langCode)
                
                guard let label else { return nil }
                
                return (page.pageUrl, label)
            }
            
            labels = .success(.init(uniqueKeysWithValues: mapped))
        } catch {
            logger.error("\(error.localizedDescription)")
            labels = .failure(error)
        }
    }
}

extension MenuReceiver {
    struct MenuLabel {
        var title: String
        var image: URL?
        
        init?(from page: Menu.Page, langCode: String) {
            let title = page.localizeInfos[langCode]?.title
            let image = page.attributeValues[langCode]?
                .compactMap { try? $0.valueAsImages() }
                .first?
                .first?
                .downloadLink
            
            guard let title, let image else { return nil }
            
            self.title = title
            self.image = URL(string: image)
        }
    }
}
