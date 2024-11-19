//
//  TabBarLabel.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 11/4/24.
//

import SwiftUI

struct TabBarLabel: View {
    var tab: any TabItem
    
    @Environment(\.menuLabels) var labels
    
    var body: some View {
        let identifier = tab.rawValue as? String
        
        if let identifier, let label = labels[identifier] {
            Label {
                Text(label.title)
            } icon: {
                AsyncImageView(url: label.image)
                    .renderMode(.template)
                    .placeholder(.shimmeringRectangle)
            }

        } else {
            AnyView(tab.defaultLabel)
        }
    }
}

#Preview {
    TabBarLabel(tab: AppViewModel.AppScreen.cart)
}
