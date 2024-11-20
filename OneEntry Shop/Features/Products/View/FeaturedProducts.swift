//
//  FeaturedProducts.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 05.04.2024.
//

import SwiftUI
import Shimmer

struct FeaturedProducts: View {
    @StateObject var featuredModel: FeaturedProductsViewModel
    @Binding var selection: AnyProduct?
    
    let columns: [GridItem] = [.init(.adaptive(minimum: 150))]
    
    var body: some View {
        if featuredModel.result?.isEmpty != true {
            Section {
                LazyVGrid(columns: columns) {
                    ForEach(featuredModel.result ?? []) { product in
                        ProductView(product)
                            .onTapGesture {
                                self.selection = product
                            }
                    }
                    
                    if featuredModel.hasMore {
                        ForEach(0...10, id: \.self) { i in
                            ProductPlaceholder()
                                .paginate {
                                    guard i == 0 else { return }
                                    
                                    await featuredModel.fetch()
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
}
