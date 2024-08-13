//
//  PaymentView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 8/13/24.
//

import SwiftUI

struct PaymentView: View {
    @State var selection: String?
    
    var body: some View {
        List(selection: $selection) {
            Text("Hello")
            Text("Hell")
            Text("Hel")
            Text("He")
            Text("H")
        }
    }
}

#Preview {
    PaymentView()
}
