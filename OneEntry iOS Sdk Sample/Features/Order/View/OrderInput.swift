//
//  OrderInput.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 8/2/24.
//

import SwiftUI

struct OrderInput<Input: View>: View {
    var title: LocalizedStringKey
    var icon: String?
    @ViewBuilder var input: Input
    
    var body: some View {
        HStack(spacing: 30) {
            Text(title)
                .foregroundStyle(.gray)
            
            input
                
            Spacer()
            
            if let icon {
                Image(systemName: icon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 15, height: 15)
                    .foregroundColor(.gray)
            }
        }
        .safeAreaInset(edge: .bottom) {
            Capsule()
                .frame(height: 1.5)
                .foregroundStyle(.gray)
        }
    }
}

#Preview {
    Group {
        OrderInput(title: "Date:", icon: "calendar"){
            DatePicker("", selection: .constant(.now), displayedComponents: .date)
                .labelsHidden()
        }
        
        OrderInput(title: "Time:", icon: "clock") {
            DatePicker("", selection: .constant(.now), displayedComponents: .hourAndMinute)
                .labelsHidden()
        }
        
        OrderInput(title: "Address:") {
            TextField("", text: .constant("str. Glavnaya"))
                .labelsHidden()
        }
    }
    .padding()
}
