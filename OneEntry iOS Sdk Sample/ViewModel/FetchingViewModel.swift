//
//  FetchingViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 29.02.2024.
//

import Foundation
import OneEntry
import Combine
import SwiftUI
import FetchingResult

@MainActor
final class FetchingViewModel: ObservableObject {
    
    @Published private(set) var status: FetchingStatus = .loading
    
    let homeReceiver = HomeReceiver()
    let catalogReceiver = CatalogReceiver()
    
    private var cancellable: Set<AnyCancellable> = []
    
    private var fetchingStatusPublisher: AnyPublisher<FetchingStatus, Never> {
        let list = [
            homeReceiver.$result
                .map(\.status.ignoringUnsuccessful)
                .eraseToAnyPublisher(),
            
            catalogReceiver.$result
                .map(\.status.ignoringUnsuccessful)
                .eraseToAnyPublisher()
        ]
        
        let initial = AnyPublisher(list[0].map{ [$0] })
        
        return list.dropFirst().reduce(into: initial) { res, b in
            res = res.combineLatest(b) { i1, i2 in
                return i1 + [i2]
            }
            .eraseToAnyPublisher()
        }       
        .map { statuses in
            statuses.finalStatus
        }
        .eraseToAnyPublisher()
    }
    
    init() {
        fetchingStatusPublisher
            .receive(on: RunLoop.main)
            .removeDuplicates()
            .sink { status in
                withAnimation {
                    self.status = status
                }
            }
            .store(in: &cancellable)
    }
        
    func fetch() async {
        await withTaskGroup(of: Void.self) { group in
            group.addTask {
                await self.homeReceiver.fetch()
            }
            
            group.addTask {
                await self.catalogReceiver.fetch()
            }
        }
    }
}
