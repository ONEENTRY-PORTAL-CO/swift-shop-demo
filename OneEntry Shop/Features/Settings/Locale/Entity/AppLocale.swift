//
//  AppLocale.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 9/11/24.
//

import Foundation
import SwiftUI

import OneEntryShared

extension EnvironmentValues {
    @Entry var locales: [AppLocale] = []
}

struct AppLocale: Identifiable, Hashable {
    var id: Int
    var name: String
    var code: String
    var image: String?
}

extension AppLocale {
    init(from locale: OneEntryShared.Locale) {
        self.id = Int(locale.id)
        self.name = locale.name
        self.code = locale.code
        self.image = locale.image
    }
}
