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
    
    @StateObject var searchModel = SearchViewModel()
    
    @EnvironmentObject var productsModel: ProductsProcessViewModel
    
    var body: some View {
        ScrollView {
            CategoriesView()
            
            ForEach(catalogModel.categories) { category in
                CategoryView(category)
                    .hidden(catalogModel.category == category)
            }
        }
        .scrollIndicators(.hidden)
        .searchable(text: $searchModel.text)
        .toolbar {
            ToolbarItemGroup(placement: .topBarLeading) {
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
        .sheet(isPresented: $sheetActive) {
            FilterView()
                .presentationDetents([.height(500), .large])
                .presentationDragIndicator(.visible)
                .environmentObject(catalogModel.filterModel)
        }
        .sheet(item: $product) { product in
            DetailProduct(product: product)
        }
    }
    
    @ViewBuilder
    private func CategoriesView() -> some View {
        ScrollView(.horizontal) {
            HStack {
                ForEach(catalogModel.categories) { category in
                    let isActive = catalogModel.category == category
                    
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
                                catalogModel.category = category
                            }
                        }
                }
            }
            .padding(.horizontal)
        }
        .scrollIndicators(.never)
    }
}

#Preview {
    NavigationStack {
        CatalogView(catalogModel: CatalogViewModel(categories: .preview))
            .adjustModelContainer()
            .environmentObject(ProductsProcessViewModel())
    }
}
