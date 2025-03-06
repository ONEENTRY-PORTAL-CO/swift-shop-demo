//
//  PaginationType.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 10/21/24.
//

import SwiftUI
import os.log

@MainActor
class PaginationObject<T> {
    @Published var result: [T]? = nil
    
    @Published var remains: Int = 30
    @Published var limit = 30
    @Published var offset = 0
    @Published var hasMore = true
    
    let logger = Logger(subsystem: "OneEntry Shop", category: "pagination")
    
    func fetch(replace: Bool = false, animated: Bool = true) async {
        let animation: Animation? = animated ? .default : .none
        
        do {
            if replace {
                self.hasMore = true
                self.offset = 0
            }
            
            let (total, items) = try await newPage()
            
            withAnimation(animation) {
                if result == nil || replace {
                    result = items
                } else {
                    result! += items
                }
                
                let diff = total - (result?.count ?? 0)
                
                self.offset += limit
                self.remains = max(0, min(30, diff))
                self.hasMore = remains > 0
            }
                                            
            if !hasMore {
                throw PaginationError.paginationEnd
            }
            
        } catch {
            if let error = error as? PaginationError, error == .paginationEnd {
                logger.info("\(error.localizedDescription)")
            } else {
                logger.error("\(error.localizedDescription)")
            }
            
            withAnimation(animation) {
                result = result ?? []
            }
        }
    }
    
    func newPage() async throws -> (total: Int, items: [T]) {
        fatalError("Method not implemented")
    }
    
    func reset() {
        self.remains = result?.count ?? 30
        self.hasMore = true
        self.offset = 0
        self.result = nil
    }
}

extension PaginationObject {
    enum PaginationError: String, LocalizedError {
        case paginationEnd = "The products in the pagination are over"
        
        var errorDescription: String? {
            rawValue
        }
    }
}
