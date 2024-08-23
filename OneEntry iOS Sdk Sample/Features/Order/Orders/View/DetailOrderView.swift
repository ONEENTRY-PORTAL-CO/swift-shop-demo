//
//  DetailOrderView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 8/21/24.
//

import SwiftUI

struct DetailOrderView: View {
    var order: Order
    var prefix: Int? = nil
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(alignment: .leading, spacing: 15) {
                Section {
                    let total = order.products.count
                    let prefix = prefix ?? total
                    
                    ForEach(order.products.prefix(prefix)) { product in
                        ProductView(product: product)
                        
                        Divider()
                    }
                    
                    if prefix < total {
                        Text("View more")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .underline()
                            .padding(.vertical, 8)
                            .foregroundStyle(.accent)
                    }
                } footer: {
                    DetailsView()
                        .font(.subheadline.weight(.regular))
                }
            }
            .padding()
        }
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("№\(order.id)")
                    .font(.headline)
                    .fontWeight(.semibold)
            }
        }
    }
    
    @ViewBuilder
    private func DetailsView() -> some View {
        Text("**Total Amount:** \(order.currency) \(order.total, specifier: "%.0f")")
        
        Text("**Status Of Payment**: ") +
        
        // TODO: Для статуса "Awaiting Payment" сделать кнопкой "оплатить"
        Text("\(order.status.title)")
            .foregroundStyle(order.status.color)
        
        Text("**Delivery:** \(order.delivery.formatted())")
        
        Text("**Address:** \(order.address)")
        
        Divider()
    }
}

#Preview {
    DetailOrderView(order: .paid)
}
