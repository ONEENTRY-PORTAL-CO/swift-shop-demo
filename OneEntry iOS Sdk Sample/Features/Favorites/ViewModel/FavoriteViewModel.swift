//
//  FavoriteViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 10/14/24.
//

import Foundation
import Combine

fileprivate extension Notification.Name {
    static let favoriteDidChange = Notification.Name("favoriteDidChange")
}

extension NotificationCenter {
    static let favorite = NotificationCenter()
}

@MainActor
final class FavoriteViewModel: ObservableObject {
    @Published private(set) var favorites: Set<AnyProduct> = []
    
    @Published private var isChanged = false
    
    private var cancellable: Set<AnyCancellable> = []
    
    init() {
        NotificationCenter.favorite
            .publisher(for: .favoriteDidChange)
            .compactMap { $0.object as? Action }
            .sink { [weak self] action in
                switch action {
                    case .insert(let product):
                        self?.favorites.insert(product)
                        
                    case .remove(let product):
                        self?.favorites.remove(product)
                }
            }
            .store(in: &cancellable)
    }
            
    func fetch() async {
        // TODO: The logic of getting selected products
    }
    
    func save() async {
        // TODO: The logic of saving selected products
        
        isChanged = false
    }
    
    func contains(_ product: any ProductType) -> Bool {
        favorites.contains(.init(product))
    }
}

extension FavoriteViewModel {
    enum Action {
        case insert(product: AnyProduct)
        case remove(product: AnyProduct)
    }
    
    static func insert(favorite: any ProductType) {
        NotificationCenter.favorite
            .post(name: .favoriteDidChange, object: Action.insert(product: .init(favorite)))
    }
    
    static func remove(favorite: any ProductType) {
        NotificationCenter.favorite
            .post(name: .favoriteDidChange, object: Action.remove(product: .init(favorite)))
    }
}
