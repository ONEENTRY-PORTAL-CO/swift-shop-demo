//
//  PaginationError.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 05.04.2024.
//

import Foundation

enum PaginationError: String, LocalizedError {
    case paginationEnd = "The products in the pagination are over"
    
    var errorDescription: String? {
        rawValue
    }
}
