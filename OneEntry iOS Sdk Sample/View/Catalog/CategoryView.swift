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
    
    private var display = true
    private let columns: [GridItem] = .init(repeating: .init(.flexible()), count: 2)
    
    init(_ category: Category) {
        let categoryModel = CategoryViewModel(category)
        
        self._categoryModel = .init(wrappedValue: categoryModel)
    }
    
    var body: some View {
        if display {
            LazyVGrid(columns: columns) {
                ForEach(categoryModel.products ?? []) { product in
                    ProductView(product: product)
                }
                
                if categoryModel.hasMore {
                    let quantity = categoryModel.quantity
                    
                    ForEach(0..<quantity, id: \.self) { i in
                        ProductPlaceholder()
                            .paginate {
                                guard i == 0 else { return }
                                
                                await categoryModel.fetch()
                            }
                    }
                    .shimmering()
                }
            }
            .padding()
        }
    }
    
    func hidden(_ display: Bool) -> Self {
        var view = self
        view.display = display
        
        return view
    }
}

#Preview {
    ScrollView {
        CategoryView(.all)
            .hidden(true)
    }
}
