//
//  AppConfig.swift
//  OneEntry Shop
//
//  Created by Archibbald on 11/20/24.
//

import Foundation

struct AppConfig {
    struct OneEntry {
        static let domain = "https://" + (Bundle.main.infoDictionary!["ONEENTRY_DOMAIN"] as! String)
        static let key = Bundle.main.infoDictionary!["ONEENTRY_API_KEY"] as! String
    }
    
    struct ReCaptcha {
        static let key = Bundle.main.infoDictionary!["RECAPTCHA_KEY"] as! String
    }
}
