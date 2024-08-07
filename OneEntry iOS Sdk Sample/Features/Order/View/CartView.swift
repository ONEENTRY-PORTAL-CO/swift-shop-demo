//
//  CartView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 31.07.2024.
//

import SwiftUI
import Shimmer

struct CartView: View {
    @EnvironmentObject var orderModel: OrderViewModel
    
    @State private var contentPosition: CGFloat = .zero
    @State private var navigationPosition: CGFloat = .zero
    @FocusState private var active: Bool
    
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
        .safeAreaInset(edge: .bottom) {
            if !active {
                PaymentButton()
                    .rect { rect in
                        navigationPosition = rect.minY
                    }
            }
        }
        .task(orderModel.fetchDeliveryDetails)
        .modify { view in
            if orderModel.cart.isEmpty {
                VStack {
                    Text("Add products to cart")
                        .font(.headline)
                        
                    Image(systemName: "cart.badge.plus")
                        .symbolRenderingMode(.multicolor)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 30, height: 30)
                }
                .padding()
            } else {
                view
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
                OrderDatePicker(displayedComponents: .date, selection: $orderModel.date)
            }
            
            OrderInput(title: "Time:", icon: "clock") {
                OrderDatePicker(displayedComponents: .hourAndMinute, selection: $orderModel.date)
            }
            
            OrderInput(title: "Address:") {
                TextField("Apple Park Way Cupertino, CA 95014 United States", text: $orderModel.address)
                    .labelsHidden()
                    .textContentType(.fullStreetAddress)
                    .focused($active)
            }
        }
    }
    
    @ViewBuilder
    private func PaymentButton() -> some View {
        let condition = contentPosition >= navigationPosition
        let deliveryExists = orderModel.delivery != nil
        let total = orderModel.cart.totalPrice + (orderModel.delivery?.price ?? 0)
        
        VStack {
            HStack {
                Text("Total amount:")
                
                Spacer()
                
                let specifier = total.isInteger ? "%.0f" : "%.2f"
                
                Text("$ \(total, specifier: specifier)")
                    .contentTransition(.numericText(value: total))
                    .animation(.default, value: total)
                    .redacted(reason: deliveryExists ? .invalidated : .placeholder)
                    .shimmering(active: !deliveryExists)
            }
            .fontWeight(.medium)
            
            AuthButton(title: "GO TO PAY") {
                
            }
            .weight(.bold)
            .foregroundStyle(.white)
        }
        .padding()
        .background(.regularMaterial.opacity(condition ? 1 : 0))
        .animation(.default.speed(1.5), value: condition)
    }
}

#Preview {
    @Previewable @ObservedObject var orderModel = OrderViewModel()
    
    CartView()
        .environmentObject(orderModel)
        .environmentObject(AppViewModel())
        .onAppear {
            orderModel.addProduct(.cat)
            orderModel.addProduct(.ninja)
        }
}
