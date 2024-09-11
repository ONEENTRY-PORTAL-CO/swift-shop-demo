//
//  SelectedLocale.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 9/11/24.
//

import Foundation

extension Locale {
    nonisolated(unsafe)
    static var selected: Locale = .current
    
    static let localeDidChangeNotification = Notification.Name("LocaleDidChangeNotification")
    
    static func change(_ locale: Locale) {
        selected = locale
        
        NotificationCenter.default
            .post(name: localeDidChangeNotification, object: locale)
    }
}

extension Locale {
    var localeCode: String {
        identifier.replacingOccurrences(of: "-", with: "_")
    }
}
