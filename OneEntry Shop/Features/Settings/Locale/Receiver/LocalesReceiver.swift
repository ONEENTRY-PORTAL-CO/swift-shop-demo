//
//  LocalesReceiver.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 9/11/24.
//

import Foundation
import FetchingResult
import SwiftyBeaver

@preconcurrency import OneEntryShared

@MainActor
final class LocalesReceiver {
    @Published private(set) var result: FetchingResult<[AppLocale]> = .loading
    
    func fetch() async {
        do {
            let locales = try await LocalesService.shared.active()
            
            result = .success(locales.map { .init(from: $0) })
        } catch {
            SwiftyBeaver.error(error)
            
            result = .failure(error)
        }
    }
}
