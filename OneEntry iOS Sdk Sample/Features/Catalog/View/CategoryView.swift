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
    
    @EnvironmentObject var favoriteModel: FavoriteViewModel
    @EnvironmentObject var orderModel: OrderViewModel
    @Environment(\.refreshStorage) var refreshStorage
        
    private var display = true
    private let columns: [GridItem] = .init(repeating: .init(.flexible()), count: 2)
    
    init(
        _ category: @autoclosure @escaping () -> CategoryViewModel,
        sort: Binding<Sort?> = .constant(nil),
        filter: Binding<Filter?> = .constant(nil)
    ) {
        self._categoryModel = .init(wrappedValue: category())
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
        .onAppear {
            categoryModel.sort = sort
            categoryModel.filter = filter
        }
        .task {
            await refreshStorage.addRefresh { [weak categoryModel] in
                await categoryModel?.fetch(replace: true)
            }
        }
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
            DetailProduct(productModel: .init(product: product)) { product in
                orderModel.addProduct(.init(product), notification: true)
            }
        }
    }
    
    @ViewBuilder
    private func ProductsGrid() -> some View {
        LazyVGrid(columns: columns) {
            ForEach(categoryModel.products ?? []) { product in
                let contains = favoriteModel.contains(product)
                
                ProductView(product)
                    .favorite(contains)
                    .onCartChange { _ in
                        if product.status == .available {
                            UserViewModel.subscribe(to: product)
                            orderModel.addProduct(product, notification: true)
                        }
                    }
                    .onFavoriteChange {
                        if contains {
                            if orderModel.cart[product] == 0 {
                                UserViewModel.unsubscribe(from: product)
                            }                                                        
                            FavoriteViewModel.remove(favorite: product)
                        } else {
                            UserViewModel.subscribe(to: product)
                            FavoriteViewModel.insert(favorite: product)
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
        CategoryView(.init(.all))
            .hidden(true)
    }
    .environmentObject(OrderViewModel())
}
