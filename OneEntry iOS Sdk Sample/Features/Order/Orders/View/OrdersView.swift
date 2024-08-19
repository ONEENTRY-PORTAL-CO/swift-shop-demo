//
//  OrdersView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 8/18/24.
//

import SwiftUI
import Shimmer

struct OrdersView: View {
    @StateObject var ordersModel = OrdersViewModel()
    
    var body: some View {
        List {
            let orders = ordersModel.orders ?? []
            
            ForEach(orders) { order in
                HStack {
                    Text("№\(order.id)")
                    
                    Spacer()
                    
                    Text(order.status.title)
                        .foregroundStyle(order.status.color)
                }
                .onAppear {
                    guard order == orders.last else { return }
                    
                    ordersModel.fetch()
                }
            }
            
            ForEach(0..<ordersModel.remains, id: \.self) { i in
                HStack {
                    Text("Identifier")
                    
                    Spacer()
                    
                    Text("Processing")
                }
                .redacted(reason: .placeholder)
                .shimmering()
            }
        }
        .animation(.default, value: ordersModel.orders)
        .animation(.default, value: ordersModel.remains)
        .onAppear(perform: ordersModel.fetch)
        .refreshable(action: ordersModel.refresh)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("My Orders")
                    .font(.headline)
                    .fontWeight(.semibold)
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
}

#Preview {
    OrdersView()
}
