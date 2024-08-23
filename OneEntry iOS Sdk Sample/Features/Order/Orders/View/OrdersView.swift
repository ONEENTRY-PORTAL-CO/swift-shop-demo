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
    @State var selection: Order? = nil
    @State var grouping: Grouping = .none
    
    @StateObject var ordersModel = OrdersViewModel()
    @StateObject var paymentModel = StripeViewModel()
    
    var body: some View {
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
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("My Orders")
                    .font(.headline)
                    .fontWeight(.semibold)
            }
            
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
    }
    
    @ViewBuilder
    private func OrderRow(_ order: Order) -> some View {
        NavigationLink {
            DetailOrderView(order: order)
        } label: {
            HStack {
                Text("№\(order.id)")
                    .foregroundStyle(.primary)
                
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
            
            // TODO: Рассылка об изменении заказа
            Button {
                
            } label: {
                Label("Subscribe to the newsletter", systemImage: "bell.badge")
            }
            
            if case .awaitingPayment = order.status {
                // TODO: Оплата неоплаченого заказа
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
}

#Preview {
    OrdersView()
}
