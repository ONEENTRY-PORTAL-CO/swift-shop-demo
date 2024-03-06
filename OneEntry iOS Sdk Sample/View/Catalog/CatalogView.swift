//
//  CatalogView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import SwiftUI

struct CatalogView: View {
    @EnvironmentObject var catalogModel: CatalogViewModel
    
    private let columns: [GridItem] = .init(repeating: .init(.flexible()), count: 2)
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack {
                    CategoriesView()
                    
                    Catalog()
                }
                .padding(.vertical)
            }
            .navigationTitle("Catalog")
        }
    }
    
    @ViewBuilder
    private func Catalog() -> some View {
        LazyVGrid(columns: columns) {
            ForEach(catalogModel.products) { product in
                ProductView(product: product)
            }
        }
        .padding(.horizontal)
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
    CatalogView()
        .adjustModelContainer()
        .environmentObject(CatalogViewModel(from: .preview))
}
