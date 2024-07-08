//
//  ProductPlaceholder.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 26.04.2024.
//

import SwiftUI

struct ProductPlaceholder: View {
    var body: some View {
        Rectangle()
            .fill(Color(uiColor: .systemGray5))
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .aspectRatio(1/1.5, contentMode: .fit)
            .frame(maxHeight: 270)
    }
}

#Preview("Placeholder", traits: .sizeThatFitsLayout) {
    ProductPlaceholder()
}
