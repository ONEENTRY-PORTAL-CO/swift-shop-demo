//
//  HomeView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import SwiftUI
import SDWebImageSwiftUI

struct HomeView: View {
    var images: ImagesResult
    @StateObject var homeModel: HomeViewModel
    
    @State private var opacity: Double = 0
    
    @EnvironmentObject var appModel: AppViewModel
    @EnvironmentObject var productsModel: ProductsProcessViewModel
    
    @Environment(\.colorScheme) var scheme
    
    var body: some View {
        ScrollView {
            HeaderView(image: images.header, opacity: $opacity)
            
            VStack(spacing: 15) {
                RecentView()
                
                CategoriesView()
                
                ContentBlocks()
            }
            .padding(.vertical)
            .background(.background)
        }
        .scrollIndicators(.hidden)
        .coordinateSpace(name: "scroll.main")
        .ignoresSafeArea(.all, edges: .top)
        .safeAreaInset(edge: .top) {
            HStack {
                let logo = images.logo
                let condition = opacity > 0.2 && scheme == .dark
                
                WebImage(url: condition ? logo.dark : logo.light)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 40)
                
                Spacer()
                
                Button {
                    appModel.sideBarActive.toggle()
                } label: {
                    Image(systemName: "sidebar.left")
                        .resizable()
                        .scaledToFit()
                }
                .frame(width: 25, height: 25)
                .tint(condition ? .accent : Color(.darkGray))
            }
            .padding(.horizontal)
            .padding(.bottom, 8)
            .background {
                Rectangle()
                    .fill(.bar)
                    .ignoresSafeArea()
                    .opacity(opacity)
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
                            productsModel.sort = block.sticker?.value?.direction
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
                            appModel.screen = .catalog
                            productsModel.category = category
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
    HomeView(images: .init(), homeModel: HomeViewModel(from: .preview))        
}
