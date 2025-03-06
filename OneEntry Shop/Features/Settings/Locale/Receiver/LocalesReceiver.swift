//
//  LocalesReceiver.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 9/11/24.
//

import Foundation
import FetchingResult
import os.log

@preconcurrency import OneEntryShared

@MainActor
final class LocalesReceiver {
    @Published private(set) var result: FetchingResult<[AppLocale]> = .loading
    
    let logger = Logger(subsystem: "OneEntry Shop", category: "locales")
    
    func fetch() async {
        do {
            let locales = try await LocalesService.shared.active()
            
            result = .success(locales.map { .init(from: $0) })
        } catch {
            logger.error("\(error.localizedDescription)")
            
            result = .failure(error)
        }
    }
}
