//
//  FeaturedProducts.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 05.04.2024.
//

import SwiftUI
import Shimmer

struct FeaturedProducts: View {
    var products: [AnyProduct]?
    @Binding var selection: AnyProduct?
    
    let columns: [GridItem] = [.init(.adaptive(minimum: 150))]
    
    var body: some View {
        if let products {
            ProductsPreview(products)
        } else {
            LoadingPreview()
        }
    }
    
    @ViewBuilder
    private func ProductsPreview(_ products: [AnyProduct]) -> some View {
        if !products.isEmpty {
            Section {
                LazyVStack {
                    LazyVGrid(columns: columns) {
                        ForEach(products) { product in
                            ProductView(product: product)
                                .onTapGesture {
                                    self.selection = product
                                }
                        }
                    }
                }
            } header: {
                Text("Featured objects")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
    
    @ViewBuilder
    private func LoadingPreview() -> some View {
        Section {
            LazyVGrid(columns: columns) {
                ForEach(0...10, id: \.self) { _ in
                    ProductPlaceholder()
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
    FeaturedProducts(selection: .constant(nil))
        .padding()
}
