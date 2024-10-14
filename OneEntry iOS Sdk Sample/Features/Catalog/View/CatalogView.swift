//
//  CatalogView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 06.03.2024.
//

import SwiftUI
import FetchingResult

actor RefreshActionStorage {
    typealias Action = @Sendable () async -> Void
    
    var actions: [Action] = []
    
    func addRefresh(action: @Sendable @escaping () async -> Void) {
        actions.append(action)
    }
}

extension EnvironmentValues {
    @Entry var refreshStorage = RefreshActionStorage()
}

struct CatalogView: View {
    var categories: [Category]
    var colors: [ProductColor]
    var stickers: [Sticker]
    @Binding var category: Category
    @Binding var filter: Filter?
    
    @State private var sort: Sort? = nil
    @State private var sheetActive = false
    
    @StateObject private var searchModel = SearchViewModel()
    
    private let filterModel: FilterViewModel
    
    @EnvironmentObject var orderModel: OrderViewModel
    @Environment(\.refreshStorage) var refreshStorage
    
    init(
        categories: [Category],
        config: CatalogConfig,
        colors: [ProductColor],
        stickers: [Sticker],
        category: Binding<Category> = .constant(.all),
        filter: Binding<Filter?> = .constant(nil)
    ) {
        self.categories = categories
        self.colors = colors
        self.stickers = stickers
        self._category = category
        self._filter = filter
        self.filterModel = FilterViewModel(from: config.minPrice, to: config.maxPrice)
    }
                        
    var body: some View {
        ZStack {
            // Here you can use if-else, but then all categories will be destroyed and the data will have to be downloaded again.
            // In such a case, the view simply disappears from the screens, but retains its state
            let condition = searchModel.text.isEmpty
            let progress: CGFloat = condition ? 1 : 0
            
            ScrollView {
                CategoriesView()
                
                ForEach(categories) { category in
                    CategoryView(
                        .init(category),
                        sort: $sort,
                        filter: $filter
                    )
                    .hidden(self.category == category)
                    .animation(.default, value: self.category)
                }
            }
            .opacity(progress)
            .zIndex(progress)
            
            SearchView(result: searchModel.result)
                .opacity(1 - progress)
                .zIndex(1 - progress)
        }
        .scrollIndicators(.hidden)
        .refreshable {
            let actions = await refreshStorage.actions
            
            await withTaskGroup(of: Void.self) { group in
                for action in actions {
                    group.addTask(operation: action)
                }
            }
        }
        .searchable(text: $searchModel.text)
        .toolbar {
            ToolbarItemGroup(placement: .topBarLeading) {
                Button {
                    sheetActive.toggle()
                } label: {
                    Image(systemName: "slider.horizontal.below.square.filled.and.square")
                }
                
                Menu {
                    Picker("Sorting", systemImage: "arrow.up.arrow.down", selection: $sort) {
                        Text("Default: disable")
                            .tag(Optional<Sort>(nil))
                        
                        Text("Low to High")
                            .tag(Sort.priceASC)
                        
                        Text("High to Low")
                            .tag(Sort.priceDESC)
                    }
                    .pickerStyle(.menu)
                } label: {
                    Image(systemName: "slider.horizontal.3")
                }
            }
        }
        .sheet(isPresented: $sheetActive) {
            FilterView(
                colors: colors,
                stickers: stickers,
                filter: $filter
            )
            .presentationDetents([.height(500), .large])
            .presentationDragIndicator(.visible)
            .environmentObject(filterModel)
        }
        .tabBarInsets()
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
                            self.category = category
                        }
                        .animation(.default, value: isActive)
                }
            }
            .padding(.horizontal)
        }
        .scrollIndicators(.never)
    }
}

#Preview {
    NavigationStack {
        CatalogView(
            categories: .preview,
            config: .init(minPrice: 0, maxPrice: 100),
            colors: [],
            stickers: [],
            category: .constant(.all),
            filter: .constant(nil)
        )
        .adjustModelContainer()
    }
}
