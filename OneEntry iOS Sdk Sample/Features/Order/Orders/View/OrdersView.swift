//
//  OrdersView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 8/18/24.
//

import SwiftUI
import Shimmer
import StripePaymentSheet

struct OrdersView: View {
    @State var grouping: Grouping = .none
    @State var destination: Destination? = nil
    
    @StateObject var ordersModel = OrdersViewModel()
    @StateObject var paymentModel = StripeViewModel()
    
    @EnvironmentObject var userModel: UserViewModel
    
    var body: some View {
        NavigationStack {
            List {
                let grouped = grouping.apply(to: ordersModel.orders ?? [])
                
                ForEach(Array(grouped.keys), id: \.self) { key in
                    let orders = grouped[key]
                    
                    if let orders, !orders.isEmpty {
                        Section(key) {
                            ForEach(orders) { order in
                                OrderRow(order)
                            }
                        }
                    }
                }
                
                ForEach(0..<ordersModel.remains, id: \.self) { i in
                    OrderPlaceholder()
                        .onAppear {
                            guard i == 0 else { return }
                            
                            ordersModel.fetch()
                        }
                }
            }
            .animation(.default, value: ordersModel.orders)
            .animation(.default, value: ordersModel.remains)
            .onAppear(perform: ordersModel.fetch)
            .refreshable(action: ordersModel.refresh)
            .paymentSheet(
                isPresented: $paymentModel.showPaymentSheet,
                paymentSheet: paymentModel.paymentSheet,
                onCompletion: paymentModel.processPaymentResult(_:)
            )
            .navigationTitle("My Orders")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu("", systemImage: "ellipsis.circle") {
                        Picker("Group", systemImage: "rectangle.3.group", selection: $grouping) {
                            Text("Disable")
                                .tag(Grouping.none)
                            
                            Text("Status")
                                .tag(Grouping.status)
                            
                            Text("Creation date")
                                .tag(Grouping.creationDate)
                        }
                        .pickerStyle(.menu)
                    }
                    .labelStyle(.iconOnly)
                }
            }
            .overlay {
                if let orders = ordersModel.orders, orders.isEmpty {
                    Text("You haven’t had a chance to place an order in our system yet. 📦")
                        .font(.title3)
                        .padding()
                }
            }
            .navigationDestination(item: $destination) { destination in
                switch destination {
                    case .details(let order):
                        DetailOrderView(order: order)
                            .tabBarVisible(false)
                    case .support(let order):
                        SupportView(supportModel: OrderSupportViewModel(order, user: userModel.user))
                            .tabBarVisible(false)
                }
            }
            .tabBarInsets()
        }
    }
    
    @ViewBuilder
    private func OrderRow(_ order: Order) -> some View {
        Button {
            destination = .details(order)
        } label: {
            HStack {
                Text("№\(order.id)")
                    .tint(.primary)
                
                Spacer()
                
                Text(order.status.title)
                    .foregroundStyle(order.status.color)
            }
        }
        .contextMenu {
            Button {
                UIPasteboard.general.string = String(order.id)
            } label: {
                Label("Copy ID", systemImage: "document.on.clipboard")
            }
            
            Button {
                destination = .support(order)
            } label: {
                Label("Appeal to support", systemImage: "person.badge.shield.checkmark")
            }
            
            if case .awaitingPayment = order.status {
                Button {
                    Task {
                        await paymentModel.pay(order: order.id)
                    }
                } label: {
                    Label("Pay", systemImage: "creditcard")
                }
            }
        } preview: {
            DetailOrderView(order: order, prefix: 2)
        }
    }
    
    @ViewBuilder
    private func OrderPlaceholder() -> some View {
        HStack {
            Text("Identifier")
            
            Spacer()
            
            Text("Processing")
        }
        .redacted(reason: .placeholder)
        .shimmering()
    }
}

extension OrdersView {
    enum Grouping {
        case none, status, creationDate
        
        func apply(to orders: [Order]) -> [String : [Order]] {
            switch self {
                case .none:
                    ["All" : orders]
                case .status:
                    .init(grouping: orders, by: \.status.title)
                    
                case .creationDate:
                    .init(grouping: orders, by: \.createdDate)
            }
        }
    }
    
    enum Destination: Hashable {
        case details(_ order: Order)
        case support(_ order: Order)
    }
}

#Preview {
    OrdersView()
        .environmentObject(UserViewModel(.preview))
}
