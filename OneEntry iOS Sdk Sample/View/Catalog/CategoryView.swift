//
//  CategoryView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 26.04.2024.
//

import SwiftUI
import FetchingResult
import Shimmer

struct CategoryView: View {
    @StateObject var categoryModel: CategoryViewModel
    
    private let columns: [GridItem] = .init(repeating: .init(.flexible()), count: 2)
    
    var body: some View {
        ScrollView {
            ProductsView(categoryModel.products ?? [])
            
            PreviewProducts()
        }
    }
    
    @ViewBuilder
    private func ProductsView(_ products: [Product]) -> some View {
        LazyVGrid(columns: columns) {
            ForEach(products) { product in
                ProductView(product: product)
            }
        }
        .padding()
    }
    
    @ViewBuilder
    private func PreviewProducts() -> some View {
        if categoryModel.hasMore {
            LazyVGrid(columns: columns) {
                let quantity = categoryModel.quantity
                
                ForEach(0..<quantity, id: \.self) { i in
                    ProductPlaceholder()
                        .paginate {
                            guard i == 0 else { return }
                            
                            await categoryModel.fetch()
                        }
                }
            }
            .padding(.horizontal)
        }
    }
}

#Preview {
    CategoryView(categoryModel: .init(.set))
}
