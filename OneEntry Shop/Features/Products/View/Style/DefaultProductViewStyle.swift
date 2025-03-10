//
//  DefaultProductViewStyle.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 10/14/24.
//

import SwiftUI

extension ProductViewStyle where Self == DefaultProductViewStyle {
    static var `default`: Self { .init() }
}

struct DefaultProductViewStyle: ProductViewStyle {
    func body(configuration: Configuration) -> some View {
        DefaultProductView(configuration: configuration)
    }
}

fileprivate struct DefaultProductView: View {
    var configuration: ProductViewStyle.Configuration
    
    @Environment(\.colorScheme) var scheme
    @Environment(\.locale) var locale
    @Environment(\.localizations) var localizations
    
    var product: any ProductType {
        configuration.product
    }
    
    var SurfaceShapeStyle: some ShapeStyle {
        Color(uiColor: scheme == .dark ? .systemGray5 : .systemGray6)
    }
    
    var Shape: some Shape {
        RoundedRectangle(cornerRadius: 20)
    }
    
    var body: some View {
        VStack {
            AsyncImageView(url: product.image)
                .placeholder(.shimmeringCircle)
                .scaledToFit()
            
            Spacer()
            
            Text(product.title)
            
            HStack {
                Text(
                    product.price.formatted(
                        .currency(code: product.currency)
                        .locale(locale)
                    )
                )
                .fontWeight(.medium)
                
                if let sale = product.sale {
                    let old = product.price + sale
                    
                    Text(
                        old.formatted(
                            .currency(code: product.currency)
                            .locale(locale)
                        )
                    )
                    .fontWeight(.medium)
                    .strikethrough()
                    .foregroundStyle(.gray)
                }
            }
            
            let status = product.status
            let condition = status == .unavailable
            let statusColor: Color = condition ? .gray : .accent
            
            Button {
                configuration.cartAction(.add)
            } label: {
                OptionalText(localizations[status.localizationIdentifier]?.localized)
                    .font(.footnote)
                    .frame(maxWidth: .infinity)
                    .padding(5)
                    .clipShape(Capsule())
                    .background(
                        Capsule()
                            .stroke(statusColor, style: .init(lineWidth: 1))
                    )
                    .foregroundStyle(statusColor)
            }
            .disabled(product.status != .available)
        }
        .padding()
        .aspectRatio(1/1.5, contentMode: .fit)
        .frame(maxHeight: 270)
        .background(SurfaceShapeStyle)
        .clipShape(Shape)
        .overlay(alignment: .topTrailing) {
            Button(action: configuration.favoriteAction) {
                Image(systemName: configuration.isFavorite ? "heart.fill" : "heart")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxWidth: 20, maxHeight: 20)
                    .padding()
            }
            .contentTransition(.symbolEffect(.replace))
            .foregroundStyle(.accent)
        }
        .overlay(alignment: .topLeading) {
            if let icon = product.sticker?.icon {
                AsyncImageView(url: product.sticker?.icon)
                    .placeholder(.shimmeringCircle)
                    .scaledToFit()
                    .frame(maxWidth: 30, maxHeight: 30)
                    .padding()
            }
        }
    }
}
