//
//  DetailProductView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 29.03.2024.
//

import SwiftUI
import SDWebImageSwiftUI
import FetchingResult

struct DetailProduct: View {
    @StateObject var productModel: ProductViewModel
    var action: ProductView.CartAction
    
    @State private var selection: AnyProduct? = nil
    @State private var detent: PresentationDetent = .medium
    
    @Environment(\.dismiss) var dismiss
    
    init(product: any ProductType, action: @escaping ProductView.CartAction = { _ in }) {
        self._productModel = .init(wrappedValue: .init(product: product))
        self.action = action
    }
    
    var product: any ProductType {
        productModel.product
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 25) {
                ProductHeader()
                                
                ProductSetView()
                
                FeaturedProducts(products: productModel.related.value, selection: $selection)
            }
            .overlay(alignment: .topTrailing) {
                XMarkButton(action: dismiss.callAsFunction)
                    .padding(.top, detent == .large ? 0 : 100)                    
            }
            .padding()
        }
        .sheet(item: $selection) { product in
            DetailProduct(product: product, action: action)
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
        .task(productModel.fetch)
    }
    
    @ViewBuilder
    private func ProductHeader() -> some View {
        LazyVStack(spacing: 25, pinnedViews: .sectionFooters) {
            Section {
                AsyncImageView(url: product.image)
                    .placeholder(.shimmeringCircle)
                    .frame(maxHeight: 150)
                
                ProductContent()
                
                Text(product.description.localized)
                    .font(.subheadline)
                    .foregroundStyle(.gray)
            } footer: {
                let status = product.status
                let condition = status == .unavailable
                let statusColor: Color = condition ? .gray : .accent
                
                Button {
                    action(.init(productModel.product))
                } label: {
                    Text(status.title.localized)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(statusColor)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .disabled(condition)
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
                ForEach(Array(products)) { product in
                    if let color = product.color {
                        ProductColorView(color: color)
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
            DetailProduct(product: AnyProduct.cat)
        }
}
