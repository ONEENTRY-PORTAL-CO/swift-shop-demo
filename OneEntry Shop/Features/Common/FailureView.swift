//
//  FailureView.swift
//  OneEntry Sdk Sample
//
//  Created by Archibbald on 01.02.2024.
//  Copyright © 2024 OneEntry. All rights reserved.
//

import SwiftUI
import SDWebImageSwiftUI

//import OneEntryShared

struct FailureView: View {
    let error: any Error
    
    @Environment(\.locale) var locale
    
    var body: some View {
        ZStack {
            PlanetsBackgroundView()
            
            VStack {
                Text(error.localizedDescription)
                    .font(.title)
                    .fontWeight(.semibold)
                    .multilineTextAlignment(.center)
                
//                if let error = error as? OneEntryException,
//                   let page = error.pageData,
//                   let attribute = page.attributeValues?[locale.identifier].image,
//                   let url = attribute.imageValues?.first?.downloadLink {
//
//                    WebImage(url: url)
//                        .resizable()
//                        .renderingMode(.template)
//                        .scaledToFit()
//                        .frame(maxWidth: 200)
//                }
            }
            .padding()
            .clipShape(RoundedRectangle(cornerRadius: 25.0))
            .padding()
        }
    }
}

#Preview {
    FailureView(error: "Something went wrong! 😢")
}
