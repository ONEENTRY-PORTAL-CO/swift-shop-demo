//
//  SetView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 03.04.2024.
//

import SwiftUI
import SDWebImageSwiftUI
import Shimmer

struct SetView: View {
    var set: ProductSet? = nil
    @Binding var selection: AnyProduct?
    
    @Environment(\.colorScheme) var scheme
    
    init(set: ProductSet? = nil, selection: Binding<AnyProduct?> = .constant(nil)) {
        self.set = set
        self._selection = selection
    }
    
    var body: some View {
        HStack(spacing: 15) {
            if let set {
                InfoView(set)
                
                ProductsView(set)
                    .padding(.vertical)
                    .layoutPriority(1)
            } else {
                Color.clear
            }
        }
        .padding()
        .background(Color(uiColor: scheme == .dark ? .systemGray5 : .systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .frame(height: 170)
        .shimmering(active: set == nil)        
        .onTapGesture {
            self.selection = set?.parent
        }
    }
    
    @ViewBuilder
    func InfoView(_ set: ProductSet) -> some View {
        VStack(alignment: .leading, spacing: 15) {
            Text(set.title)
            
            HStack(spacing: 15) {
                Text("$ \(set.price, specifier: "%.0f")")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.accent)
                
                Text("$ \(set.oldPrice, specifier: "%.0f")")
                    .font(.footnote)
                    .foregroundStyle(.gray)
                    .strikethrough()
            }
            
            Button("APPLY") {
                
            }
            .font(.subheadline)
            .padding(.horizontal, 25)
            .padding(.vertical, 3)
            .overlay {
                Capsule()
                    .stroke(.accent, lineWidth: 1.5)
            }
        }
        .frame(minWidth: 100)
    }
    
    @ViewBuilder
    func ProductsView(_ set: ProductSet) -> some View {
        HStack {
            let products = set.products.prefix(2)
            
            ForEach(products) { product in
                SimilarProduct(product)
                
                if product != products.last {
                    Image(systemName: "plus")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 15)
                        .font(.body.bold())
                }
            }
        }
    }
    
    @ViewBuilder
    func SimilarProduct(_ product: AnyProduct) -> some View {
        WebImage(url: product.image)
            .resizable()
            .scaledToFit()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(scheme == .dark ? AnyShapeStyle(.background) : AnyShapeStyle(.white))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .onTapGesture {
                self.selection = product
            }
    }
}

#Preview("Black Cat / Black Cat", traits: .sizeThatFitsLayout) {
    SetView(set: .preview)
        .padding()
}

#Preview("Fetching", traits: .sizeThatFitsLayout) {
    SetView()
        .padding()
}
