//
//  SystemLocalizationViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 10/30/24.
//

import Foundation
import os.log
import HMToasts

@preconcurrency import OneEntryShared

@MainActor
final class SystemLocalizationViewModel: ObservableObject, LocalizationObject {
    @Published var localizations: [String : String] = [:]
    
    let logger = Logger(subsystem: "OneEntry Shop", category: "locales")
    
    func fetchLocalizations() async {
        await fetchLocalizations(from: "system_content")
        
        do {
            let langCode = Locale.selected.identifier
            let block = try await BlockService.shared.byMarker(marker: "system_content", langCode: langCode)
            let attributes = block.attributeValues[langCode]
            let mapped: [(String, String)]? = attributes?.compactMap {
                guard let string = try? $0.value.valueAsString() else { return nil }
                
                return ($0.key, string)
            }
            let localizations = Dictionary(uniqueKeysWithValues: mapped ?? [])
            
            for (key, value) in localizations {
                self.localizations[key] = value
            }
            
        } catch {
            logger.error("\(error.localizedDescription)")
            
            Toast.shared.present(
                title: "Error",
                symbol: error.localizedDescription,
                tint: .red
            )
        }
    }
}
