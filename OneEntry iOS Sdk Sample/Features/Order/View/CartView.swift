//
//  CartView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 31.07.2024.
//

import SwiftUI

struct CartView: View {
    @EnvironmentObject var orderModel: OrderViewModel
    
    var body: some View {
        ScrollView {
            ProductsView()
                .safeAreaInset(edge: .bottom, spacing: 40) {
                    InputsView()
                }
        }
        .navigationTitle("Placing an Order")
    }

    @ViewBuilder
    private func ProductsView() -> some View {
        VStack {
            ForEach(orderModel.cart.tupled, id: \.product.id) { product, quantity in
                ProductView(product: product, quantity: quantity) {
                    orderModel.removeProduct(product)
                } plus: {
                    orderModel.addProduct(product)
                } trash: {
                    orderModel.removeAll(product)
                }
            }
            
            DeliveryView(delivery: orderModel.delivery)
        }
        .padding()
        .scrollIndicators(.hidden)
        .animation(.default, value: orderModel.cart)
    }
    
    @ViewBuilder
    private func InputsView() -> some View {
        
    }
}

#Preview {
    @Previewable @ObservedObject var orderModel = OrderViewModel()
    
    NavigationStack {
        CartView()
    }
    .environmentObject(orderModel)
    .task {
        await orderModel.fetchDeliveryDetails()
        
        orderModel.addProduct(.cat)
        orderModel.addProduct(.ninja)
    }
}
