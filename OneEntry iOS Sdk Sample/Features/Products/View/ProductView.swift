//
//  ProductView.swift
//  OneEntry Sdk Sample
//
//  Created by Archibbald on 24.01.2024.
//  Copyright © 2024 OneEntry. All rights reserved.
//

import SwiftUI
import OneEntry
import SDWebImageSwiftUI
import SwiftData
import Shimmer

struct ProductView: View {
    typealias CartAction = ProductViewStyle.Configuration.CartAction
    
    var product: any ProductType
    
    private var _isFavorite = false
    private var _favoriteAction: () -> Void = { }
    private var _cartAction: CartAction = { _ in }
    
    init(_ product: any ProductType) {
        self.product = product
    }
    
    @Environment(\.productStyle) var style
    
    var body: some View {
        AnyView(
            style.body(
                configuration: .init(
                    product: product,
                    isFavorite: _isFavorite,
                    favoriteAction: _favoriteAction,
                    cartAction: _cartAction
                )
            )
        )
    }
}

extension ProductView {
    func favorite(_ isFavorite: Bool) -> Self {
        var view = self
        view._isFavorite = isFavorite
        
        return view
    }
    
    func onFavoriteChange(perform action: @escaping () -> Void) -> Self {
        var view = self
        view._favoriteAction = action
        
        return view
    }
    
    func onCartChange(perform action: @escaping CartAction) -> Self {
        var view = self
        view._cartAction = action
        
        return view
    }
}

#Preview("Catalog product", traits: .sizeThatFitsLayout) {
    ProductView(AnyProduct.cat)
}
