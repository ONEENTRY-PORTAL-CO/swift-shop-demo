//
//  CartView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 31.07.2024.
//

import SwiftUI
import Shimmer
import StripePaymentSheet

struct CartView: View {
    var address = ""
    
    @EnvironmentObject var orderModel: OrderViewModel
    @EnvironmentObject var favoriteModel: FavoriteViewModel
    @EnvironmentObject var authModel: AuthViewModel
    
    @State var contentPosition: CGFloat = .zero
    @State var navigationPosition: CGFloat = .zero
    @State var calendarPopover = false
    @State var authentication = false
    
    @FocusState var active: Bool
    
    @StateObject var paymentModel = StripeViewModel()
    
    var isAuthorized: Bool {
        authModel.user.isAuthorized
    }
    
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
        .refreshable {
            await orderModel.fetch(replace: true)
        }
        .paymentSheet(
            isPresented: $paymentModel.showPaymentSheet,
            paymentSheet: paymentModel.paymentSheet,
            onCompletion: paymentModel.processPaymentResult(_:)
        )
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
        .tabBarInsets()
        .onAppear {
            orderModel.address = address
        }
        .sheet(
            isPresented: .init(
                get: { !isAuthorized && authentication },
                set: { authentication = $0 }
            )
        ) {
            NavigationStack {
                AccountManagementView()
                    .dismiss()
            }
            .tabBarVisible(false)
            .presentationCompactAdaptation(.fullScreenCover)
        }
    }
    
    @ViewBuilder
    private func ProductsView() -> some View {
        VStack {
            ForEach(orderModel.cart.tupled, id: \.product.id) { product, quantity in
                ProductView(product)
                    .onCartChange { action in
                        switch action {
                            case .add: orderModel.addProduct(product)
                            case .remove: orderModel.removeProduct(product)
                            case .removeAll: orderModel.removeAll(product)
                        }
                    }
                    .productStyle(.cart(quantity: quantity))
                    .onDisappear {
                        if !favoriteModel.contains(product) {
                            UserViewModel.unsubscribe(from: product)
                        }
                    }
            }
            
            DeliveryView(delivery: orderModel.delivery)
        }
    }
    
    @ViewBuilder
    private func InputsView() -> some View {
        VStack {
            let dateMessage = orderModel.dateMessage
            let addressMessage = orderModel.addressMessage
            
            OrderInput(title: "Date:", icon: "calendar"){
                OrderDatePicker(displayedComponents: .date, selection: $orderModel.date)
            }
            .message(dateMessage?.localized)
            .animation(.default, value: dateMessage)
            
            OrderInput(title: "Time:", icon: "clock") {
                Button {
                    calendarPopover = true
                } label: {
                    let time = orderModel.time
                    
                    Text(time?.name ?? "Choose")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .foregroundStyle(time == nil ? .gray : .primary)
                }
                .buttonStyle(.plain)
                .popover(isPresented: $calendarPopover) {
                    TimePickerPopover()
                        .onSelect {
                            orderModel.time = $0
                            calendarPopover = false
                        }
                        .padding()
                        .presentationBackground(.clear)
                        .presentationCompactAdaptation(.popover)
                }
            }
            .message(dateMessage?.localized)
            .animation(.default, value: dateMessage)
            
            OrderInput(title: "Address:") {
                TextField("Apple Park Way Cupertino, CA 95014 United States", text: $orderModel.address)
                    .labelsHidden()
                    .textContentType(.fullStreetAddress)
                    .focused($active)
            }
            .message(addressMessage?.localized)
            .animation(.default, value: addressMessage)
        }
    }
    
    @ViewBuilder
    private func PaymentButton() -> some View {
        let condition = contentPosition >= navigationPosition
        let deliveryExists = orderModel.delivery != nil
        let total = orderModel.cart.totalPrice + (orderModel.delivery?.price ?? 0)
        let isValid = orderModel.isValid
        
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
            
            AuthButton(title: isAuthorized ? "GO TO PAY" : "SIGN IN/UP") {
                authentication = !isAuthorized
                
                guard let order = orderModel.order, isAuthorized else { return }
                
                Task {
                    await paymentModel.generateOrderAndPay(from: order)
                }
            }
            .weight(.bold)
            .loadable(paymentModel.loading)
            .foregroundStyle(.white)
            .opacity(isValid ? 1 : 0.4)
            .disabled(!isValid)
            .animation(.default, value: isValid)
            .animation(.default, value: paymentModel.loading)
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
