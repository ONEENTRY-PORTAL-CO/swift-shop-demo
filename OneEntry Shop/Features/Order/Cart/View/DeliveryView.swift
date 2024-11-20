//
//  DeliveryView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 8/2/24.
//

import SwiftUI
import Shimmer

struct DeliveryView: View {
    var delivery: Delivery?
    
    @Namespace private var namespace
    
    var body: some View {
        HStack {
            if let delivery {
                DeliveryDetails(delivery)
            } else {
                PreviewDetails()
            }
        }
        .frame(height: 60)
        .shimmering(active: delivery == nil)
        .animation(.default, value: delivery)
    }
    
    @ViewBuilder
    private func PreviewDetails() -> some View {
        RoundedRectangle(cornerRadius: 5)
            .fill(Color(uiColor: .systemGray5))
            .frame(maxWidth: 70)
            .matchedGeometryEffect(id: "delivery.image", in: namespace)
        
        VStack(alignment: .leading) {
            Text("Delivery")
                .font(.subheadline)
                .opacity(0.8)
                .redacted(reason: .placeholder)
                .matchedGeometryEffect(id: "delivery.title", in: namespace)
            
            Spacer()
            
            Text(verbatim: "$ 2")
                .bold()
                .redacted(reason: .placeholder)
                .matchedGeometryEffect(id: "delivery.price", in: namespace)
        }
        .padding(.vertical, 5)
        
        Spacer()
    }
    
    @ViewBuilder
    private func DeliveryDetails(_ delivery: Delivery) -> some View {
        AsyncImageView(url: delivery.image)
            .placeholder(.shimmeringCircle)
            .renderMode(.template)
            .foregroundStyle(.accent)
            .padding()
            .frame(maxWidth: 70)
            .background(.regularMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 5))
            .matchedGeometryEffect(id: "delivery.image", in: namespace)
        
        VStack(alignment: .leading) {
            Text(delivery.title)
                .font(.subheadline)
                .opacity(0.8)
                .matchedGeometryEffect(id: "delivery.title", in: namespace)
            
            Spacer()
            
            Text("$ \(delivery.price, specifier: "%.0f")")
                .bold()
                .matchedGeometryEffect(id: "delivery.price", in: namespace)
        }
        .padding(.vertical, 5)
        
        Spacer()
    }
}

#Preview("DeliveryView", traits: .sizeThatFitsLayout) {
    Group {
        DeliveryView()
        DeliveryView(delivery: .preview)
    }
    .padding()
}
