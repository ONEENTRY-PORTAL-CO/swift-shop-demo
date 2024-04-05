//
//  FeaturedProducts.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 05.04.2024.
//

import SwiftUI
import Shimmer

struct FeaturedProducts: View {
    @StateObject var featuredModel: FeaturedViewModel
    
    let columns: [GridItem] = [.init(.adaptive(minimum: 150))]        
    
    init(for product: any ProductType) {
        self._featuredModel = .init(wrappedValue: .init(product: product))
    }
    
    var body: some View {
        if let products = featuredModel.products {
            ProductsPreview(products)
        } else {
            LoadingPreview()
                .task {
                    await featuredModel.fetch()
                }
        }
    }
    
    @ViewBuilder
    private func ProductsPreview(_ products: [Product]) -> some View {
        if !products.isEmpty {
            Section {
                LazyVGrid(columns: columns) {
                    ForEach(products.prefix(4)) { product in
                        ProductView(product: product)
                    }
                }
            } header: {
                HStack {
                    Text("Featured objects")
                    
                    Spacer()
                    
                    Button("More") {
                        
                    }
                }
            }
        }
    }
    
    @ViewBuilder
    private func LoadingPreview() -> some View {
        Section {
            LazyVGrid(columns: columns) {
                ForEach(0...3, id: \.self) { _ in
                    Rectangle()
                        .fill(Color(uiColor: .systemGray5))
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .aspectRatio(1/1.5, contentMode: .fit)
                        .frame(maxHeight: 270)
                }
            }
        } header: {
            HStack {
                Text("Featured objects")
                
                Spacer()
                
                Text("More")
                    .foregroundStyle(.accent)
            }
            .redacted(reason: .placeholder)
        }
        .shimmering()
    }
}

#Preview {
    FeaturedProducts(for: Product.cat)
        .padding()
}
