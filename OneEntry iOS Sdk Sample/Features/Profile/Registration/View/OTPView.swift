//
//  OTPView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 22.07.2024.
//

import SwiftUI

extension Binding<String> {
    func limit(_ length: Int) ->Self {
        if self.wrappedValue.count > length {
            DispatchQueue.main.async {
                self.wrappedValue = String(self.wrappedValue.prefix(length))
            }
        }
        return self
    }
}

struct OTPView: View {
    var quantity: Int
    @Binding var code: String
    
    @FocusState private var focused: Bool
    
    private var borderStyle: AnyShapeStyle = .init(.clear)
    
    init(quantity: Int = 6, code: Binding<String>) {
        self.quantity = quantity
        self._code = code
    }
    
    var body: some View {
        HStack(spacing: 15) {
            ForEach(0..<quantity, id: \.self) { index in
                FieldView(index)
            }
        }
        .background {
            TextField("", text: $code.limit(quantity))
                .keyboardType(.numberPad)
                .textContentType(.oneTimeCode)
                /// - Hiding it Out
                .frame(width: 1, height: 1)
                .opacity(0.001)
                .blendMode(.screen)
                .focused($focused)
        }
        .onAppear {
            focused = true
        }
    }
    
    @ViewBuilder
    private func FieldView(_ index: Int) -> some View {
        let corners = RoundedRectangle(cornerRadius: 8)
        
        ZStack {
            if code.count > index {
                let start = code.startIndex
                let offset = code.index(start, offsetBy: index)
                let character = code[offset]
                
                Text(String(character))
            } else {
                Text(verbatim: " ")
            }
        }
        .font(.title)
        .frame(width: 40, height: 60)
        .background {
            corners
                .strokeBorder(borderStyle, lineWidth: 1.5)
        }
        .background(.regularMaterial, in: corners)
    }
}

extension OTPView {
    func border<S: ShapeStyle>(_ style: S) -> Self {
        var view = self
        view.borderStyle = .init(style)
        
        return view
    }
}

#Preview {
    @Previewable @State var code = ""
    
    OTPView(code: $code)
}
