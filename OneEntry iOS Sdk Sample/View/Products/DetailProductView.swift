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
    
    @State private var selection: Product? = nil
    @State private var showPlaceholder = true
    @State private var detent: PresentationDetent = .medium
    
    @Environment(\.dismiss) var dismiss
    
    init(product: any ProductType) {
        self._productModel = .init(wrappedValue: .init(product: product))
    }
    
    var product: any ProductType {
        productModel.product
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 25) {
                ProductHeader()
                                
                ProductSetView()
                
                FeaturedProducts(for: product, selection: $selection)
            }
            .overlay(alignment: .topTrailing) {
                XMarkButton(action: dismiss.callAsFunction)
                    .padding(.top, detent == .large ? 0 : 100)                    
            }
            .padding()
        }
        .sheet(item: $selection) { product in
            DetailProduct(product: product)
        }
        .presentationBackground {
            RoundedRectangle(cornerRadius: 25.0)
                .fill(.background)
                .padding(.top, detent == .large ? 0 : 100)
                .animation(.default.speed(2), value: detent)
        }
        .presentationDetents([.medium, .large], selection: $detent)
        .presentationDragIndicator(.hidden)
        .scrollIndicators(.hidden)
        .task {
            await productModel.fetch()
        }
    }
    
    @ViewBuilder
    private func ProductHeader() -> some View {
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
                SetView(set: set, selection: $selection)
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

#Preview {
    Text("Hello, World")
        .sheet(isPresented: .constant(true)) {
            DetailProduct(product: Product.cat)
        }
}
