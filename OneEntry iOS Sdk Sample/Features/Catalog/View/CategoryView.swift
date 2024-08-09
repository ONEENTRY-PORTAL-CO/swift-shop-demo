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
    @Binding var sort: Sort?
    @Binding var filter: Filter?
    
    @State private var selection: AnyProduct? = nil
    
    @EnvironmentObject var orderModel: OrderViewModel
        
    private var display = true
    private let columns: [GridItem] = .init(repeating: .init(.flexible()), count: 2)
    
    init(
        _ category: Category,
        sort: Binding<Sort?> = .constant(nil),
        filter: Binding<Filter?> = .constant(nil)
    ) {
        let categoryModel = CategoryViewModel(
            category,
            sort: sort.wrappedValue,
            filter: filter.wrappedValue
        )
        
        self._categoryModel = .init(wrappedValue: categoryModel)
        self._sort = sort
        self._filter = filter
    }
    
    var body: some View {
        VStack {
            if display {
                if categoryModel.products?.count != 0 {
                    ProductsGrid()
                } else {
                    Text("No products were found 😢")
                }
            }
        }
        .padding(display ? 16 : 0)
        .onChange(of: sort) { _, _ in
            categoryModel.sort = sort
            categoryModel.filter = filter
            
            if display {
                Task {
                    await categoryModel.fetch(replace: true)
                }
            } else {
                categoryModel.reset()
            }
        }
        .onChange(of: filter) { _, _ in
            categoryModel.sort = sort
            categoryModel.filter = filter
            categoryModel.reset()
        }
        .zIndex(display ? 2 : 1)
        .sheet(item: $selection) { product in
            DetailProduct(product: product) { product in
                orderModel.addProduct(product, notification: true)
            }
        }
    }
    
    @ViewBuilder
    private func ProductsGrid() -> some View {
        LazyVGrid(columns: columns) {
            ForEach(categoryModel.products ?? []) { product in
                ProductView(product: product) { product in
                    if product.status == .available {
                        orderModel.addProduct(product, notification: true)
                    } else {
                        UserViewModel.subscribe(to: product)
                    }
                }
                .onTapGesture {
                    selection = product
                }
                .disabled(!display)
            }
            
            if categoryModel.hasMore {
                let quantity = categoryModel.quantity
                
                ForEach(0..<quantity, id: \.self) { i in
                    ProductPlaceholder()
                        .id(UUID())
                        .paginate {
                            guard i == 0 else { return }
                            
                            await categoryModel.fetch()
                        }
                }
                .shimmering()
            }
        }
    }
    
    // MARK: - Modifiers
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
    .environmentObject(OrderViewModel())
}
