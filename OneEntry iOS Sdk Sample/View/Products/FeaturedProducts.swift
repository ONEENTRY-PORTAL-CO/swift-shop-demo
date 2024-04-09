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
    @Binding var selection: Product?
    
    let columns: [GridItem] = [.init(.adaptive(minimum: 150))]        
    
    init(for product: any ProductType, selection: Binding<Product?> = .constant(nil)) {
        self._featuredModel = .init(wrappedValue: .init(product: product, limit: 10))
        self._selection = selection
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
                LazyVStack {
                    LazyVGrid(columns: columns) {
                        ForEach(products) { product in
                            ProductView(product: product)
                                .onTapGesture {
                                    self.selection = product
                                }
                        }
                    }
                    
                    if featuredModel.hasMore {
                        LoadingPreview()
                            .task {
                                await featuredModel.fetch()
                            }
                    }
                }
            } header: {
                Text("Featured objects")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .animation(.default, value: featuredModel.hasMore)
        }
    }
    
    @ViewBuilder
    private func LoadingPreview() -> some View {
        Section {
            LazyVGrid(columns: columns) {
                ForEach(0...10, id: \.self) { _ in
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
