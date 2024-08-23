//
//  DetailOrderView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 8/21/24.
//

import SwiftUI
import StripePaymentSheet

struct DetailOrderView: View {
    var order: Order
    var prefix: Int? = nil
    
    @StateObject var paymentModel = StripeViewModel()
    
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
        .paymentSheet(
            isPresented: $paymentModel.showPaymentSheet,
            paymentSheet: paymentModel.paymentSheet,
            onCompletion: paymentModel.processPaymentResult(_:)
        )
    }
    
    @ViewBuilder
    private func DetailsView() -> some View {
        Text("**Total Amount:** \(order.currency) \(order.total, specifier: "%.0f")")
        
        HStack {
            Text("**Status Of Payment**: ")
            
            Button("\(order.status.title)") {
                Task {
                    await paymentModel.pay(order: order.id)
                }
            }
            .disabled(order.status != .awaitingPayment)
            .foregroundStyle(order.status.color)
        }
        
        Text("**Delivery:** \(order.delivery.formatted())")
        
        Text("**Address:** \(order.address)")
        
        Divider()
    }
}

#Preview {
    DetailOrderView(order: .paid)
}
