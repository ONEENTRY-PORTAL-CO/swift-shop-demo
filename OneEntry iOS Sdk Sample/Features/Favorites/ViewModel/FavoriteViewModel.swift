//
//  FavoriteViewModel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 10/14/24.
//

import Foundation
import Combine
import SwiftyBeaver
import HMToasts
import OneEntry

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
                self?.isChanged = true
                
                switch action {
                    case .insert(let product):
                        self?.favorites.insert(product)
                        
                    case .remove(let product):
                        self?.favorites.remove(product)
                }
            }
            .store(in: &cancellable)
        
        NotificationCenter.default
            .publisher(for: UserViewModel.productDidChanged)
            .compactMap { $0.object as? (id: Int, price: Double?, status: ProductNotification.Product.Status) }
            .sink { [weak self] notification in
                guard let self else { return }
                
                let identifier = notification.status.identifier
                let title = notification.status.info.title
                let product = favorites.first(where: { $0.id == notification.id })
                
                guard var product else { return }
                
                if let price = notification.price {
                    product.price = price
                }
                
                if let title {
                    product.status = .init(id: identifier, title: title)
                }
                
                favorites.remove(product)
                favorites.insert(product)
            }
            .store(in: &cancellable)
    }
            
    func fetch(replace: Bool = false) async {
        do {
            let langCode = Locale.selected.identifier
            let user = try await AuthService.shared.user(state: User.State.self)
            let ids = user.state.favorites ?? []
            
            let products = await withTaskGroup(of: OneEntryProduct?.self, returning: [OneEntryProduct].self) { group in
                for id in ids {
                    group.addTask {
                        return try? await CatalogService.shared.product(with: id, langCode: langCode)
                    }
                }
                
                var result: [OneEntryProduct] = []
                for await product in group {
                    if let product {
                        result.append(product)
                    }
                }
                
                return result
            }
            
            if replace {
                favorites.removeAll()
            }
            
            for product in products {
                guard let mapped = AnyProduct(from: product) else { continue }
                
                self.favorites.insert(mapped)
            }
            
        } catch {
            SwiftyBeaver.error(error.localizedDescription)
        }
    }
    
    func save() async {                
        guard isChanged else { return }
        
        do {
            let langCode = Locale.selected.identifier
            let user = try await AuthService.shared.user(state: User.State.self)
            let ids = favorites.map(\.id)
            
            try await AuthService.shared.changeUser(
                form: "reg",
                langCode: langCode,
                type: User.State.self,
                state: .init(favorites: ids, cart: user.state.cart)
            )
            
            isChanged = false
        } catch {
            SwiftyBeaver.error(error.localizedDescription)
        }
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
