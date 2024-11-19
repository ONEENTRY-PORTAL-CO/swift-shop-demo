//
//  ProductViewStyle.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 10/14/24.
//

import SwiftUI

extension EnvironmentValues {
    @Entry var productStyle: any ProductViewStyle = DefaultProductViewStyle()
}

extension View {
    @ViewBuilder
    func productStyle<S: ProductViewStyle>(_ style: S) -> some View {
        self
            .environment(\.productStyle, style)
    }
}

struct ProductViewStyleConfiguration {
    typealias CartAction = (ActionType) -> Void
    enum ActionType {
        case add
        case remove
        case removeAll
    }
    
    var product: any ProductType
    var isFavorite: Bool
    var favoriteAction: () -> Void = { }
    var cartAction: CartAction = { _ in }
}

protocol ProductViewStyle {
    associatedtype Body: View
    
    typealias Configuration = ProductViewStyleConfiguration
    
    @MainActor @ViewBuilder
    func body(configuration: Configuration) -> Body
}
