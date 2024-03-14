//
//  FailureView.swift
//  OneEntry Sdk Sample
//
//  Created by Archibbald on 01.02.2024.
//  Copyright © 2024 OneEntry. All rights reserved.
//

import SwiftUI

struct FailureView: View {
    let message: String
    
    var body: some View {
        ZStack {
            PlanetsBackgroundView()
            
            VStack {
                Text(message)
                    .font(.title)
                    .fontWeight(.semibold)
                    .multilineTextAlignment(.center)
                
                Image("dall.pink")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 200)
            }
            .padding()
            .background(.thinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 25.0))
            .padding()
        }
    }
}

#Preview {
    FailureView(message: "Something went wrong! 😢")
}
