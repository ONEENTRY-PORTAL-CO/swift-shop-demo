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
    typealias CartAction = (any ProductType) -> Void
    
    @StateObject var productModel: ProductViewModel
    var action: CartAction = { _ in }
    
    @State private var selection: AnyProduct? = nil
    @State private var detent: PresentationDetent = .medium
    
    @Environment(\.dismiss) var dismiss
    @Environment(\.locale) var locale
    @Environment(\.localizations) var localizations
    @Environment(\.colorScheme) var scheme
    
    var product: any ProductType {
        productModel.product
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 25) {
                ProductHeader()
                                
                SetView(for: product, selection: $selection)
                
                FeaturedProducts(featuredModel: .init(product), selection: $selection)
            }
            .overlay(alignment: .topTrailing) {
                XMarkButton(action: dismiss.callAsFunction)
                    .padding(.top, detent == .large ? 0 : 100)                    
            }
            .padding()
        }
        .sheet(item: $selection) { product in
            DetailProduct(
                productModel: .init(product: product),
                action: action
            )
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
                let unavailableColor = Color(uiColor: scheme == .dark ? .systemGray5 : .systemGray6)
                let statusColor: Color = condition ? unavailableColor : .accent
                let primaryColor: Color = condition ? .primary : .white
                
                Button {
                    action(product)
                } label: {
                    OptionalText(localizations[status.localizationIdentifier]?.localized)
                        .fontWeight(.bold)
                        .foregroundStyle(primaryColor)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .disabled(product.status != .available)
                .background(statusColor)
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
            
            HStack {
                Text(
                    product.price.formatted(
                        .currency(
                            code: product.currency
                        )
                        .locale(locale)
                    )
                )
                
                if let sale = product.sale {
                    let old = product.price + sale
                    
                    Text(
                        old.formatted(
                            .currency(
                                code: product.currency
                            )
                            .locale(locale)
                        )
                    )
                    .strikethrough()
                    .foregroundStyle(.gray)
                }
            }
            .font(.title3)
            .fontWeight(.medium)
            
            Variants()
        }
        .frame(maxHeight: .infinity)
    }
    
    @ViewBuilder
    private func Variants() -> some View {
        let columns: [GridItem] = .init(repeating: .init(.flexible(), alignment: .leading), count: 3)
        
        FetchingResultView(productModel.similar) { products in
            LazyVGrid(columns: columns, alignment: .leading) {
                ForEach(Array(products).sorted(by: { $0.colors.count > $1.colors.count })) { product in
                    ColorsContainerView(colors: product.colors)
                        .foregroundStyle(.gray, .clear)
                        .onTapGesture {
                            withAnimation {
                                productModel.product = product
                            }
                        }
                }
            }
        } loading: {
            HStack {
                ColorsContainerView.Placeholder()
                ColorsContainerView.Placeholder()
            }
        }
    }        
}

#Preview {
    Text("Hello, World")
        .sheet(isPresented: .constant(true)) {
            DetailProduct(productModel: .init(product: AnyProduct.cat))
        }
}
