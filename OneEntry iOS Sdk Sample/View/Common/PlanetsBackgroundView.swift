//
//  GreetingsView.swift
//  OneEntry Sdk Sample
//
//  Created by Archibbald on 09.01.2024.
//  Copyright © 2024 OneEntry. All rights reserved.
//

import SwiftUI

struct PlanetsBackgroundView: View {
    var body: some View {
        GeometryReader { geometry in
            
            let size = geometry.size
            
            ZStack {
                LinearGradient.background.ignoresSafeArea()
                
                Image("planet.orange")
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: size.height * 0.12)
                    .offset(x: size.width / 3, y: -size.height / 3)
                
                Image("stars")
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(.white)
                    .offset(y: -170)
                    .rotationEffect(.degrees(-15))
                
                Image("planet.pink")
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: size.height / 4)
                    .offset(x: -size.width / 2.5, y: -size.height / 8)
                
                Image("stars")
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(.white)
                
                Image("stars")
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(.white)
                    .offset(y: 150)
                    .rotationEffect(.degrees(15))
                    .scaleEffect(1.2)
                
                Image("planet.orange")
                    .resizable()
                    .scaledToFit()
                    .offset(x: size.width / 3, y: size.height / 3)
            }
        }
    }
}

#Preview {
    PlanetsBackgroundView()        
}
