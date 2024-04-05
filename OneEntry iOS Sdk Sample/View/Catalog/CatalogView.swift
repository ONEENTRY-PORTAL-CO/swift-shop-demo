//
//  CatalogView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import SwiftUI
import FetchingResult

struct CatalogView: View {
    @StateObject var catalogModel: CatalogViewModel
    
    @State var sheetActive = false
    @State var product: Product? = nil
    @State var detent: PresentationDetent = .medium
    
    @StateObject var searchModel = SearchViewModel()
    
    @EnvironmentObject var productsModel: ProductsProcessViewModel
    
    private let columns: [GridItem] = .init(repeating: .init(.flexible()), count: 2)
    
    var body: some View {
        Group {
            ScrollView {
                LazyVStack {
                    if searchModel.text.isEmpty {
                        CategoriesView()
                        Catalog(products: catalogModel.products)
                    } else {
                        FetchingResultView(searchModel.result) { products in
                            Catalog(products: products)
                        } loading: {
                            ProgressView()
                        } failure: { error in
                            Text(error.localizedDescription)
                        }
                    }
                }
                .padding()
            }                       
        }
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button {
                    sheetActive.toggle()
                } label: {
                    Image(systemName: "slider.horizontal.below.square.filled.and.square")
                }
                
                Menu {
                    ForEach(ProductsProcessViewModel.SortDirection.allCases, id: \.self) { sort in
                        Button {
                            let condition = productsModel.sort == sort
                            productsModel.sort = condition ? nil : sort
                        } label: {
                            sort.label
                        }
                    }
                } label: {
                    Image(systemName: "slider.horizontal.3")
                }
            }
        }
        .searchable(text: $searchModel.text)
        .sheet(isPresented: $sheetActive) {
            FilterView()
                .presentationDetents([.height(500), .large])
                .presentationDragIndicator(.visible)
                .environmentObject(catalogModel.filterModel)
        }
        .sheet(item: $product) { product in
            DetailProduct(product: product)
                .presentationBackground {
                    RoundedRectangle(cornerRadius: 25.0)
                        .fill(.background)
                        .padding(.top, detent == .large ? 0 : 100)
                        .animation(.default.speed(2), value: detent)
                }
                .presentationDetents([.medium, .large], selection: $detent)
                .presentationDragIndicator(.hidden)
        }
    }
    
    @ViewBuilder
    private func Catalog(products: [Product]) -> some View {
        LazyVGrid(columns: columns) {
            ForEach(products) { product in
                ProductView(product: product)
                    .onTapGesture {
                        self.product = product
                    }
            }
            .transition(.scale)
        }
    }
    
    @ViewBuilder
    private func CategoriesView() -> some View {
        ScrollView(.horizontal) {
            HStack {
                ForEach(catalogModel.categories) { category in
                    let isActive = productsModel.category == category
                    
                    Text(category.title)
                        .font(.subheadline)
                        .foregroundStyle(isActive ? Color.primary.opacity(0.5) : Color.gray)
                        .padding(8)
                        .background {
                            Capsule()
                                .fill(.gray.opacity(isActive ? 0.4 : 0))
                                .stroke(.gray.opacity(isActive ? 0 : 0.4), style: .init(lineWidth: 2))
                        }
                        .clipShape(Capsule())
                        .onTapGesture {
                            withAnimation {
                                let condition = productsModel.category == category
                                
                                productsModel.category = condition ? nil : category
                            }
                        }
                }
            }
            .padding(.horizontal)
        }
        .padding([.horizontal, .top], -16)
        .scrollIndicators(.never)
    }
}

#Preview {
    CatalogView(catalogModel: CatalogViewModel(from: .preview))
        .adjustModelContainer()
        .environmentObject(ProductsProcessViewModel())
}
