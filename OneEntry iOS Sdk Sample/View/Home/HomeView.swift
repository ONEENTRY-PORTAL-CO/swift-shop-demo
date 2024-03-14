//
//  HomeView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import SwiftUI
import Navigation

struct HomeView: View {
    @EnvironmentObject var appModel: AppViewModel
    @EnvironmentObject var homeModel: HomeViewModel
    @EnvironmentObject var sortModel: ProductsProcessViewModel
    
    @Environment(\.sideMenuStatus) var status
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 15) {
                    RecentView()
                    
                    CategoriesView()
                    
                    ContentBlocks()
                }
                .padding(.vertical)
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
            }
        }
    }
    
    @ViewBuilder
    private func RecentView() -> some View {
        ScrollView(.horizontal) {
            HStack {
                ForEach(homeModel.recent) { block in
                    RecentProductView(block: block)
                        .transitionScrolling()
                        .onTapGesture {
                            appModel.screen = .catalog
                            sortModel.sort = block.sticker?.value?.direction
                        }
                }
            }
            .padding(.horizontal)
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
            .padding(.horizontal)
        }
        .scrollIndicators(.never)
    }
    
    @ViewBuilder
    private func ContentBlocks() -> some View {
        ForEach(homeModel.content) { block in
            BannerView(block: block)
        }
        .padding(.horizontal)
    }
}

#Preview {
    HomeView()
        .environmentObject(HomeViewModel(from: .preview))
}
