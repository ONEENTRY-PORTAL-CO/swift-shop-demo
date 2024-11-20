//
//  OptionalText.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 10/30/24.
//

import SwiftUI
import Shimmer

struct OptionalText: View {
    var text: LocalizedStringKey?
    
    var _placeholder: LocalizedStringKey = "No text"
    var _hidden: Bool = true
    
    public init(_ text: LocalizedStringKey? = nil) {
        self.text = text
    }
    
    var body: some View {
        ZStack {
            if let text {
                Text(text)
            } else {
                Text(_placeholder)
                    .redacted(reason: _hidden ? .placeholder : .invalidated)
                    .shimmering(active: _hidden)
            }
        }
        .animation(.default, value: text)
    }
}

extension OptionalText {
    func placeholder(_ placeholder: LocalizedStringKey = "No Text", hidden: Bool = true) -> Self {
        var view = self
        view._placeholder = placeholder
        view._hidden = hidden
        
        return view
    }
}

#Preview("OptionalText", traits: .sizeThatFitsLayout) {
    Group {
        OptionalText("Hello, World")
        
        OptionalText()
            .placeholder("Hello, World")
    }
    .padding()
}
