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
    var input: Input
    
    private var message: FieldMessage? = nil
    
    init(
        title: LocalizedStringKey,
        icon: String? = nil,
        @ViewBuilder input: () -> Input
    ) {
        self.title = title
        self.icon = icon
        self.input = input()
    }
    
    var body: some View {
        VStack(alignment: .leading) {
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
                    .fill(message?.color ?? .gray)
                    .frame(height: 1)
            }
            
            if let message {
                HStack {
                    message.image?
                        .resizable()
                        .scaledToFit()
                        .frame(width: 13, height: 13)
                    
                    Text(message.message)
                        .font(.subheadline)
                }
                .foregroundColor(message.color)
            }
        }
    }
}

extension OrderInput {
    func message(
        _ message: LocalizedStringKey? = nil,
        image: Image = .init(systemName: "exclamationmark.circle"),
        color: Color = .red
    ) -> Self {
        var view = self
        view.message = if let message {
            .init(
                image: image,
                message: message,
                color: color
            )
        } else {
            nil
        }
        
        return view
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
        .message("Some failure")
    }
    .padding()
}
