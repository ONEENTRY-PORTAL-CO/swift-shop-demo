//
//  SearchView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 03.05.2024.
//

import SwiftUI
import FetchingResult
import Shimmer

struct SearchView: View {
    var result: FetchingResult<[AnyProduct]>
    
    private let columns: [GridItem] = .init(repeating: .init(.flexible()), count: 2)
    
    var body: some View {
        FetchingResultView(result) { products in
            ScrollView {
                LazyVGrid(columns: columns) {
                    ForEach(products) { product in
                        ProductView(product: product)
                    }
                }
                .padding()
            }
        } loading: {
            ScrollView {
                LazyVGrid(columns: columns) {
                    ForEach(0..<30) { _ in
                        ProductPlaceholder()
                    }
                }
                .shimmering()
                .padding()
            }
        } failure: { error in
            Text(error.localizedDescription)
                .padding()
        }        
    }
}

#Preview {
    SearchView(result: .success([]))
}
