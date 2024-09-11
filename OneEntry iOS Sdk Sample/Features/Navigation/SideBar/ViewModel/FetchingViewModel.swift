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
    let filterReceiver = FilterReceiver()
    
    private var cancellable: Set<AnyCancellable> = []
    
    private var fetchingStatusPublisher: AnyPublisher<FetchingStatus, Never> {
        let list = [
            homeReceiver.$content
                .map(\.status.ignoringUnsuccessful)
                .eraseToAnyPublisher(),
            
            homeReceiver.$images
                .map(\.status.ignoringUnsuccessful)
                .eraseToAnyPublisher(),
            
            filterReceiver.$config
                .map(\.status.ignoringUnsuccessful)
                .eraseToAnyPublisher(),
        ]
        
        let initial = AnyPublisher(list[0].map { [$0] })                
        
        return list
            .dropFirst()
            .reduce(into: initial) { res, b in
                res = res.combineLatest(b) { i1, i2 in
                    return i1 + [i2]
                }
                .eraseToAnyPublisher()
            }            
            .map(\.finalStatus)
            .eraseToAnyPublisher()
    }
    
    init() {
        fetchingStatusPublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] status in
                withAnimation {
                    self?.status = status
                }
            }
            .store(in: &cancellable)
        
        NotificationCenter.default
            .publisher(for: Locale.localeDidChangeNotification)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                withAnimation {
                    self?.status = .loading
                }
            }
            .store(in: &cancellable)
    }
        
    func fetch() async {
        async let home: () = homeReceiver.fetch()
        async let filter: () = filterReceiver.fetch()
        
        _ = await (home, filter)
    }
}
