//
//  HomeView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var homeModel: HomeViewModel
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack {
                    RecentView()
                    
                    CategoriesView()
                }
            }
            .navigationTitle("Catalog")
        }
    }
    
    @ViewBuilder
    private func RecentView() -> some View {
        ScrollView(.horizontal) {
            HStack {
                ForEach(homeModel.recent) { block in
                    RecentProductView(block: block)
                        .transitionScrolling()
                }
            }
            .padding()
        }
        .scrollIndicators(.never)
    }
    
    @ViewBuilder
    private func CategoriesView() -> some View {
        ScrollView(.horizontal) {
            HStack {
                ForEach(homeModel.categories) { category in
                    Text(category.title)
                        .font(.subheadline)
                        .foregroundStyle(Color.gray)
                        .padding(8)
                        .background {
                            Capsule()
                                .stroke(.gray.opacity(0.4), style: .init(lineWidth: 2))
                        }
                        .clipShape(Capsule())
                        .onTapGesture {
                            homeModel.category = category
                        }
                }
            }
            .padding()
        }
        .scrollIndicators(.never)
    }
}

#Preview {
    HomeView()
        .environmentObject(HomeViewModel(from: .preview))
}
