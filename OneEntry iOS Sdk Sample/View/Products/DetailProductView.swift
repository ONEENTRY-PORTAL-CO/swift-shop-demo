//
//  DetailProductView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 29.03.2024.
//

import SwiftUI
import SDWebImageSwiftUI
import FetchingResult
import Shimmer

struct DetailProduct: View {
    @StateObject var productModel: ProductViewModel
    
    @State private var showPlaceholder = true
    
    init(product: any ProductType) {
        self._productModel = .init(wrappedValue: .init(product: product))
    }
    
    var product: any ProductType {
        productModel.product
    }
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 25, pinnedViews: .sectionFooters) {
                Section {
                    WebImage(url: product.image)
                        .resizable()
                        .onSuccess {_, _, _ in
                            withAnimation {
                                showPlaceholder = false
                            }
                        }
                        .overlay {
                            if showPlaceholder {
                                Circle()
                                    .fill(Color(uiColor: .systemGray5))
                                    .shimmering()
                            }
                        }
                        .scaledToFit()
                        .frame(maxHeight: 200)
                    
                    ProductContent()
                    
                    Text(product.description.localized)
                        .font(.subheadline)
                        .foregroundStyle(.gray)
                } footer: {
                    Button("ADD TO CART") {
                        
                    }
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.accent)
                    .clipShape(Capsule())
                }
                
                ProductSetView()
            }
            .padding()
        }
        .task {
            async let similar: () = productModel.fetchSimilar()
            async let set: () = productModel.fetchSimilarSet()
            async let featured: () = productModel.fetchFeatured()
            
            _ = await (similar, featured, set)
        }
    }
    
    @ViewBuilder
    private func ProductContent() -> some View {
        VStack(alignment: .leading) {
            Text(product.title)
                .font(.title2)
            
            HStack {
                RatingView(rate: product.rate, max: 5)
                    .foregroundStyle(.accent)
                
                Text("\(product.rate, specifier: "%.1f")")
                    .font(.headline)
                    .fontWeight(.medium)
                
                Text("\(Int.random(in: 0...10000))")
                    .font(.footnote)
                    .foregroundStyle(.gray)
            }
            .frame(maxWidth: .infinity, maxHeight: 20, alignment: .leading)
            
            Text("$ \(product.price, specifier: "%.0f")")
                .font(.title3)
                .fontWeight(.medium)
            
            Variants()
        }
        .frame(maxHeight: .infinity)
    }
    
    @ViewBuilder
    private func Variants() -> some View {        
        FetchingResultView(productModel.similar) { products in
            HStack {
                ForEach(products) { product in
                    if let color = product.color {
                        let condition = product.id == self.product.id
                        
                        ProductColorView(color: color, selection: condition ? .accent : nil)
                            .onTapGesture {
                                withAnimation {
                                    productModel.product = product
                                }
                            }
                    }
                }
            }
        } loading: {
            HStack {
                ProductColorView()
                ProductColorView()
            }
        }
    }
    
    @ViewBuilder
    private func ProductSetView() -> some View {
        FetchingResultView(productModel.set) { set in
            Section {
                SetView(set: set)
            } header: {
                Text("This items are cheaper together")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        } loading: {
            Section {
                SetView()
            } header: {
                Text("This items are cheaper together")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .redacted(reason: .placeholder)
            }
        }
    }
}

struct DetailPreview: View {
    @State var detent: PresentationDetent = .medium
    
    var body: some View {
        Text("Hello, World")
            .sheet(isPresented: .constant(true)) {
                DetailProduct(product: Product.cat)
                    .presentationBackground {
                        RoundedRectangle(cornerRadius: 25.0)
                            .fill(.background)
                            .padding(.top, detent == .large ? 0 : 100)
                            .animation(.default.speed(2), value: detent)
                    }
                    .presentationDetents([.medium, .large], selection: $detent)
                    .presentationDragIndicator(.hidden)
            }
    }
}

#Preview {
    DetailPreview()
}
