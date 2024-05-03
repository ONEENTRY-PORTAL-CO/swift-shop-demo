//
//  CatalogView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import SwiftUI
import FetchingResult

struct CatalogView: View {
    @State var sheetActive = false
    @State var product: Product? = nil
    
    @StateObject var catalogModel: CatalogViewModel
    @StateObject var searchModel: SearchViewModel
    
    init(_ categories: [Category]) {
        let catalogModel = CatalogViewModel(categories: categories)
        
        self._catalogModel = .init(wrappedValue: catalogModel)
        self._searchModel = .init(wrappedValue: .init())
    }
    
    var body: some View {
        ScrollView {
            CategoriesView()
            
            ForEach(catalogModel.categories) { category in
                CategoryView(category, sort: $catalogModel.sort)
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
                    let sort = catalogModel.sort
                    
                    Button("Price: Low to High") {
                        catalogModel.sort = sort == .priceASC ? nil : .priceASC
                    }
                    
                    Button("Price: High to Low") {
                        catalogModel.sort = sort == .priceDESC ? nil : .priceDESC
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
        CatalogView(.preview)
            .adjustModelContainer()
    }
}
