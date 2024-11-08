//
//  HomeView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import SwiftUI
import SDWebImageSwiftUI

struct HomeView: View {
    var header: ImagesResult
    var content: ContentResult
    @Binding var category: Category
    @Binding var filter: Filter?
    
    @State private var opacity: Double = 0
    
    @EnvironmentObject var appModel: AppViewModel
    
    @Environment(\.colorScheme) var scheme
    @Environment(\.menuLabels) var labels
            
    var body: some View {
        ScrollView {
            HeaderView(
                title: (labels["home"]?.title ?? "Catalog").localized,
                description: "Endless posibilities in one system",
                image: scheme == .dark ? header.header.dark : header.header.light,
                opacity: $opacity
            )
            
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
                let logo = header.logo
                let condition = opacity > 0.2 && scheme == .dark
                
                WebImage(url: condition ? logo.dark : logo.light)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 40)
                
                Spacer()
                
                let color: Color = scheme == .dark ? .accent : .black
                
                Button {
                    appModel.sideBarActive.toggle()
                } label: {
                    Image(systemName: "sidebar.left")
                        .resizable()
                        .scaledToFit()
                }
                .frame(width: 25, height: 25)
                .tint(condition ? .accent : color)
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
        .tabBarInsets()
    }
    
    @ViewBuilder
    private func RecentView() -> some View {
        ScrollView(.horizontal) {
            HStack {
                ForEach(content.recent) { block in
                    Button {
                        onBlockPressed(block.template)
                    } label: {
                        RecentProductView(block: block)
                    }
                    .buttonStyle(.plain)
                    .transitionScrolling()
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
                ForEach(content.categories) { category in
                    Text(category.title.localized)
                        .font(.subheadline)
                        .foregroundStyle(Color.gray)
                        .padding(8)
                        .background {
                            Capsule()
                                .stroke(.gray.opacity(0.4), style: .init(lineWidth: 2))
                        }
                        .clipShape(Capsule())
                        .onTapGesture {
                            self.category = category
                            self.appModel.screen = .catalog
                        }
                }
            }
            .padding(.horizontal)
        }
        .scrollIndicators(.never)
    }
    
    @ViewBuilder
    private func ContentBlocks() -> some View {
        ForEach(content.content) { block in
            Button {
                onBlockPressed(block.template)
            } label: {
                BannerView(block: block)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal)
    }
}

private extension HomeView {
    func onBlockPressed(_ template: BlockTemplate) {
        switch template {
            case .youtube(let link):
                guard let url = URL(string: link), UIApplication.shared.canOpenURL(url) else { return }
                
                UIApplication.shared.open(url)
                
            case .horizontal(let sticker), .vertical(let sticker):
                appModel.screen = .catalog
                
                filter = .init(
                    price: filter?.price,
                    sticker: sticker,
                    color: filter?.color
                )
        }
    }
}

#Preview {
    HomeView(
        header: .init(),
        content: .preview,
        category: .constant(.all),
        filter: .constant(nil)
    )
    .environmentObject(AppViewModel())
}
