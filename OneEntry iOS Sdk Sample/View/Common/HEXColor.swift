//
//  HEXColor.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 01.04.2024.
//

import SwiftUI

extension Color {
    init(hex: String) {
        var cleanHexCode = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        cleanHexCode = cleanHexCode.replacingOccurrences(of: "#", with: "")
        print(cleanHexCode)
        var rgb: UInt64 = 0
        
        Scanner(string: cleanHexCode).scanHexInt64(&rgb)
        
        let redValue = Double((rgb >> 16) & 0xFF) / 255.0
        let greenValue = Double((rgb >> 8) & 0xFF) / 255.0
        let blueValue = Double(rgb & 0xFF) / 255.0
        self.init(red: redValue, green: greenValue, blue: blueValue)
    }
}

#Preview("Blue", traits: .sizeThatFitsLayout) {
    Color(hex: "#4292FFFE")
        .scaledToFit()
}

#Preview("Gray", traits: .sizeThatFitsLayout) {
    Color(hex: "#A8A9B5")
        .scaledToFit()
}

#Preview("Navy", traits: .sizeThatFitsLayout) {
    Color(hex: "#26579AFE")
        .scaledToFit()
}

#Preview("Green", traits: .sizeThatFitsLayout) {
    Color(hex: "#34FD48")
        .scaledToFit()
}

#Preview("Yellow", traits: .sizeThatFitsLayout) {
    Color(hex: "#FFE100")
        .scaledToFit()
}

#Preview("Pink", traits: .sizeThatFitsLayout) {
    Color(hex: "#FA1FE4")
        .scaledToFit()
}

#Preview("Purple", traits: .sizeThatFitsLayout) {
    Color(hex: "#702DC6")
        .scaledToFit()
}

#Preview("Orange", traits: .sizeThatFitsLayout) {
    Color(hex: "#EC722B")
        .scaledToFit()
}
