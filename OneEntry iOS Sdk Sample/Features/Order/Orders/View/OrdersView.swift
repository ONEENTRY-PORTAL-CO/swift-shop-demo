//
//  OrdersView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 8/18/24.
//

import SwiftUI
import Shimmer

struct OrdersView: View {
    @State var selection: Order? = nil
    
    @StateObject var ordersModel = OrdersViewModel()
    
    var body: some View {
        List {
            let orders = ordersModel.orders ?? []
            
            ForEach(orders) { order in
                OrderRow(order)
                    .onAppear {
                        guard order == orders.last else { return }
                        
                        ordersModel.fetch()
                    }
            }
            
            ForEach(0..<ordersModel.remains, id: \.self) { _ in
                OrderPlaceholder()
            }
        }
        .animation(.default, value: ordersModel.orders)
        .animation(.default, value: ordersModel.remains)
        .onAppear(perform: ordersModel.fetch)
        .refreshable(action: ordersModel.refresh)
        .toolbar {
            // TODO: Разноплановая сортировка заказов и разбиение их по секциям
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
    
    @ViewBuilder
    private func OrderRow(_ order: Order) -> some View {
        // TODO: Добавить кнопку "Напомнить" и Preview в контекстное меню
        NavigationLink {
            Text("Order: \(order.id)")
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

#Preview {
    OrdersView()
}
