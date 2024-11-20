//
//  AppConfig.swift
//  OneEntry Shop
//
//  Created by Archibbald on 11/20/24.
//

import Foundation

struct AppConfig {
    struct OneEntry {
        static let domain = ProcessInfo.processInfo.environment["ONEENTRY_DOMAIN"]!
        static let key = ProcessInfo.processInfo.environment["ONEENTRY_API_KEY"]!
    }
    
    struct ReCaptcha {
        static let key = ProcessInfo.processInfo.environment["RECAPTCHA_KEY"]!
    }
}
