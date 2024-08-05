//
//  CartView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 31.07.2024.
//

import SwiftUI

struct CartView: View {
    @EnvironmentObject var orderModel: OrderViewModel
    @EnvironmentObject var appModel: AppViewModel
    
    @State private var contentPosition: CGFloat = .zero
    @State private var navigationPosition: CGFloat = .zero
    
    var body: some View {
        ScrollView {
            VStack(spacing: 40) {
                ProductsView()
                InputsView()
            }
            .padding()
            .rect { rect in
                contentPosition = rect.maxY
            }
            .scrollIndicators(.hidden)
            .animation(.default, value: orderModel.cart)
        }
        .navigationTitle("Placing an Order")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    appModel.sideBarActive.toggle()
                } label: {
                    Image(systemName: "sidebar.left")
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            PaymentButton()
                .rect { rect in
                    navigationPosition = rect.minY
                }
        }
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
    
    @ViewBuilder
    private func PaymentButton() -> some View {
        let condition = contentPosition >= navigationPosition
        
        VStack {
            HStack {
                Text("Total amount:")
                
                Spacer()
                
                Text("$ \(36)")
            }
            .fontWeight(.medium)
            
            AuthButton(title: "GO TO PAY") {
                
            }
            .weight(.bold)
            .foregroundStyle(.white)
        }
        .padding()
        .background(.regularMaterial.opacity(condition ? 1 : 0))
        .animation(.default, value: condition)
    }
}

#Preview {
    @Previewable @ObservedObject var orderModel = OrderViewModel()
    
    NavigationStack {
        CartView()
    }
    .environmentObject(orderModel)
    .environmentObject(AppViewModel())
    .task {
        await orderModel.fetchDeliveryDetails()
        
        orderModel.addProduct(.cat)
        orderModel.addProduct(.ninja)
    }
}
