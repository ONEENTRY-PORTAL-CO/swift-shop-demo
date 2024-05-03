//
//  CatalogView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import SwiftUI
import FetchingResult

struct CatalogView: View {
    @State var categories: [Category]
    @Binding var category: Category
    
    @State private var sort: Sort? = nil
    @State private var sheetActive = false
    @State private var product: Product? = nil
    
    @StateObject private var searchModel = SearchViewModel()
                        
    var body: some View {
        Group {
            if searchModel.text.isEmpty {
                ScrollView {
                    CategoriesView()
                    
                    ForEach(categories) { category in
                        CategoryView(category, sort: $sort)
                            .hidden(self.category == category)
                    }
                }
            } else {
                SearchView(result: searchModel.result)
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
                    Button("Price: Low to High") {
                        sort = sort == .priceASC ? nil : .priceASC
                    }
                    
                    Button("Price: High to Low") {
                        sort = sort == .priceDESC ? nil : .priceDESC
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
                .environmentObject(FilterViewModel(min: 0, max: 100))
        }
        .sheet(item: $product) { product in
            DetailProduct(product: product)
        }
    }
    
    @ViewBuilder
    private func CategoriesView() -> some View {
        ScrollView(.horizontal) {
            HStack {
                ForEach(categories) { category in
                    let isActive = self.category == category
                    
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
                                self.category = category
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
        CatalogView(categories: .preview, category: .constant(.all))
            .adjustModelContainer()
    }
}
