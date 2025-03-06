//
//  LocalizationObject.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 10/30/24.
//

import Foundation
import os.log
import HMToasts

import OneEntryShared
import OneEntryAttributesSets

@MainActor
protocol LocalizationObject: AnyObject {
    var localizations: [String : String] { get set }
    
    func fetchLocalizations(from set: String) async
    func fetchLocalizations() async
}

extension LocalizationObject {
    func fetchLocalizations(from set: String) async {
        do {
            let langCode = Locale.selected.identifier
            let attributes = try await AttributesSetsService.shared.attributes(
                marker: set,
                langCode: langCode
            )
            
            let localizations: [(String, String)] = attributes.compactMap {
                guard let title = $0.localizeInfos.title else { return nil }
                
                return ($0.marker, title)
            }
            
            self.localizations = .init(uniqueKeysWithValues: localizations)
            
        } catch {
            let logger = Logger(subsystem: "OneEntry Shop", category: "locales")
            
            logger.error("\(error.localizedDescription)")
            
            Toast.shared.present(
                title: error.localizedDescription,
                symbol: "exclamationmark.shield",
                tint: .red
            )
        }
    }
    
    func fetchLocalizations() async {
        fatalError("fetchLocalizations() has not been implemented")
    }
}
