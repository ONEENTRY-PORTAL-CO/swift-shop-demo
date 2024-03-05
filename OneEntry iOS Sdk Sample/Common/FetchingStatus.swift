//
//  FetchingStatus.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 29.02.2024.
//

import Foundation

enum FetchingResult<Result> {
    case success(Result)
    case failure(Error)
    case loading
    
    var status: FetchingStatus {
        switch self {
            case .success(_): .success
            case .failure(let error): .failure(error)
            case .loading: .loading
        }
    }
    
    var value: Result? {
        guard case .success(let result) = self else {
            return nil
        }

        return result
    }
}

enum FetchingStatus: Equatable {
    case success
    case failure(Error)
    case loading
    
    static func == (lhs: FetchingStatus, rhs: FetchingStatus) -> Bool {
        switch (lhs, rhs) {
            case (.success, .success): true
            case (.loading, .loading): true
            case (.failure(let lhsError), .failure(let rhsError)): lhsError.localizedDescription == rhsError.localizedDescription
            default: false
        }
    }
    
    var ignoringUnsuccessful: FetchingStatus {
        if case .failure(_) = self {
            return .success
        }
        
        return self
    }
}

// MARK: - Transformation of the status array
extension [FetchingStatus] {
    var finalStatus: FetchingStatus {
        for status in self {
            switch status {
                case .success: continue
                case .failure(let error): return .failure(error)
                case .loading: return .loading
            }
        }
        
        return .success
    }
}
