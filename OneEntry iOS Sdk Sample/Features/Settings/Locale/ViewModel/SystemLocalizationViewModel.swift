//
//  SystemLocalizationViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 10/30/24.
//

import Foundation

@MainActor
final class SystemLocalizationViewModel: ObservableObject, LocalizationObject {
    @Published var localizations: [String : String] = [:]
}
