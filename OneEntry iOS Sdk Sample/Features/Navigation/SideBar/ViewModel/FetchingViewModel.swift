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
    let localesReceiver = LocalesReceiver()
    let menuReceiver = MenuReceiver()
    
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
            
            localesReceiver.$result
                .map(\.status.ignoringUnsuccessful)
                .eraseToAnyPublisher(),
            
            menuReceiver.$labels
                .map(\.status.ignoringUnsuccessful)
                .eraseToAnyPublisher()
        ]
        
        return list
            .combine()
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
        async let locales: () = localesReceiver.fetch()
        async let menu: () = menuReceiver.fetch()
        
        _ = await (home, filter, locales, menu)
    }
}
