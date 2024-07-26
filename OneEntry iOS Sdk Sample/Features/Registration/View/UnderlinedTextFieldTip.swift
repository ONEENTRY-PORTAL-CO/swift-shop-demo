//
//  UnderlinedTextFieldTip.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 26.07.2024.
//

import SwiftUI

struct UnderlinedTextFieldTip: View {
    var title: LocalizedStringKey
    var description: LocalizedStringKey? = nil
    var image: Image? = nil
    
    @State private var height: CGFloat = .zero
    
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        HStack(alignment: .top) {
            image?
                .resizable()
                .scaledToFit()
                .foregroundStyle(.red)
                .frame(maxWidth: 30, maxHeight: 30)
            
            VStack(alignment: .leading) {
                Text(title)
                    .bold()
                
                if let description {
                    Text(description)
                        .font(.subheadline)
                        .foregroundStyle(.gray)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            
            Spacer()
            
            Button(action: dismiss.callAsFunction) {
                Image(systemName: "xmark")
                    .fontWeight(.semibold)
                    .foregroundStyle(.gray)
            }
        }
        .background {
            GeometryReader { geometry in
                Color.clear
                    .onAppear {
                        height = geometry.size.height
                    }
            }
        }
        .frame(height: height)
        .padding()
        .presentationBackground(.regularMaterial)
        .presentationCompactAdaptation(.none)
    }
}

#Preview {
    @Previewable @State var popover = false
    
    Button("Popover") {
        popover.toggle()
    }
    .popover(isPresented: $popover) {
        UnderlinedTextFieldTip(
            title: "Some failure",
            description: "Something went wrong",
            image: .init(systemName: "exclamationmark.triangle.fill")
        )
    }
}
