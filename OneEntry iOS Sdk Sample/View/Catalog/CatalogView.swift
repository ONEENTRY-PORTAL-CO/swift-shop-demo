//
//  CatalogView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import SwiftUI

struct CatalogView: View {
    @EnvironmentObject var catalogModel: CatalogViewModel
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack {
                    
                }
            }
            .safeAreaInset(edge: .top) {
                CategoriesView()
            }
            .navigationTitle("Catalog")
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
                }
            }
            .padding(.horizontal)
        }
        .scrollIndicators(.never)
    }
}

#Preview {
    CatalogView()
        .environmentObject(CatalogViewModel(from: .preview))
}
