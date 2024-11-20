//
//  FilterError.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 09.04.2024.
//

import Foundation

enum FilterError: String, LocalizedError {
    case nothingWasFound = "No products were found for this request 😥"
    
    var errorDescription: String? { rawValue }
}
