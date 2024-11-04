//
//  MenuReceiver.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 11/4/24.
//

import Foundation
import FetchingResult
import SwiftyBeaver
import Combine
import OneEntry

@MainActor
final class MenuReceiver {
    @Published private(set) var labels: FetchingResult<[String : MenuLabel]> = .loading
    
    func fetch() async {
        do {
            let langCode = Locale.selected.identifier
            let menu = try await ProjectService.shared.menu(with: "main", langCode: langCode)
            let mapped: [(String, MenuLabel)] = menu.pages.compactMap { page in
                let label = MenuLabel(from: page, langCode: langCode)
                
                guard let label else { return nil }
                
                return (page.pageUrl, label)
            }
            
            labels = .success(.init(uniqueKeysWithValues: mapped))
        } catch {
            SwiftyBeaver.error(error)
            labels = .failure(error)
        }
    }
}

extension MenuReceiver {
    struct MenuLabel {
        var title: String
        var image: URL
        
        init?(from page: OneEntryMenuPage, langCode: String) {
            let title = page.localizeInfos?[langCode]?.title
            let image = page.attributeValues?[langCode]
                .page_icon?
                .imageValues?
                .first?
                .downloadLink
            
            guard let title, let image else { return nil }
            
            self.title = title
            self.image = image
        }
    }
}
