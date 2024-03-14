//
//  CatalogView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import SwiftUI
import Navigation

struct CatalogView: View {
    @State var sheetActive = false
    
    @EnvironmentObject var productsModel: ProductsProcessViewModel
    @EnvironmentObject var catalogModel: CatalogViewModel
    @EnvironmentObject var searchModel: SearchViewModel
    
    @Environment(\.sideMenuStatus) var status
    
    private let columns: [GridItem] = .init(repeating: .init(.flexible()), count: 2)
    
    var body: some View {
        NavigationStack {
            Group {
                if searchModel.result.status != .loading {
                    ScrollView {
                        VStack {
                            CategoriesView()
                            
                            Catalog()
                        }
                        .padding(.vertical)
                    }
                } else {
                    ProgressView()
                }
            }
            .navigationTitle("Catalog")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        status.toggle()
                    } label: {
                        Image(systemName: "sidebar.left")
                    }
                }
                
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
        }
        .searchable(text: $searchModel.text)
        .sheet(isPresented: $sheetActive) {
            FilterView()
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)                
                .environmentObject(catalogModel.filterModel)
        }
    }
    
    @ViewBuilder
    private func Catalog() -> some View {
        LazyVGrid(columns: columns) {
            ForEach(catalogModel.products) { product in
                ProductView(product: product)
            }
            .transition(.scale)
        }
        .padding(.horizontal)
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
        .scrollIndicators(.never)
    }
}

#Preview {
    CatalogView()
        .adjustModelContainer()
        .environmentObject(CatalogViewModel(from: .preview))
        .environmentObject(ProductsProcessViewModel())
}
