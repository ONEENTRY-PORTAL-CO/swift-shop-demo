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
    var product: any ProductType
    @Binding var selection: AnyProduct?
    
    @StateObject var setVM = MultiplyViewModel()
    
    @Environment(\.colorScheme) var scheme
    
    init(for product: any ProductType, selection: Binding<AnyProduct?> = .constant(nil)) {
        self.product = product
        self._selection = selection
    }
    
    var set: ProductSet? {
        setVM.set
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
                    .task {
                        await setVM.fetch(for: product)
                    }
            }
        }
        .padding()
        .background(Color(uiColor: scheme == .dark ? .systemGray5 : .systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .frame(height: 170)
        .shimmering(active: set == nil)        
        .onTapGesture {
            guard let set else { return }
            
            self.selection = .init(set)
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
                
                Text("$ \(set.price + set.sale, specifier: "%.0f")")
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
            SimilarProduct(set.images.first)
            
            Image(systemName: "plus")
                .resizable()
                .scaledToFit()
                .frame(width: 15)
                .font(.body.bold())
            
            SimilarProduct(set.images.second)
        }
    }
    
    @ViewBuilder
    func SimilarProduct(_ image: URL?) -> some View {
        WebImage(url: image)
            .resizable()
            .scaledToFit()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(scheme == .dark ? AnyShapeStyle(.background) : AnyShapeStyle(.white))
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

#Preview("Black Cat / Black Cat", traits: .sizeThatFitsLayout) {
    SetView(for: AnyProduct.cat)
        .padding()
}
