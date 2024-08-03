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
            VStack {
                ProductsView()
            }
            .safeAreaInset(edge: .bottom, spacing: 40) {
                InputsView()
            }
            .padding()
            .scrollIndicators(.hidden)
            .animation(.default, value: orderModel.cart)
        }
        .navigationTitle("Placing an Order")
    }
    
    @ViewBuilder
    private func ProductsView() -> some View {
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
    
    @ViewBuilder
    private func InputsView() -> some View {
        VStack {
            OrderInput(title: "Date:", icon: "calendar"){
                OrderDatePicker(displayedComponents: .date, selection: .constant(.now))
            }
            
            OrderInput(title: "Time:", icon: "clock") {
                OrderDatePicker(displayedComponents: .hourAndMinute, selection: .constant(.now))
            }
            
            OrderInput(title: "Address:") {
                TextField("", text: .constant("str. Glavnaya"))
                    .labelsHidden()
                    .textContentType(.fullStreetAddress)
            }
        }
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
