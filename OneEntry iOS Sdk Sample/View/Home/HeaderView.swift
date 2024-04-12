//
//  HeaderView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 11.04.2024.
//

import SwiftUI
import SDWebImageSwiftUI

struct HeaderView: View {
    var areas: EdgeInsets = .init()
    @Binding var opacity: Double
    
    @State private var offset: CGFloat = 0
    
    var body: some View {
        WebImage(url: URL(string: "https://sdk-sample.oneentry.cloud/cloud-static/files/project/page/50/image/home.header.png"))
            .resizable()
            .scaledToFill()
            .clipShape(Rectangle())
            .frame(width: UIScreen.main.bounds.width, height: offset > 0 ? offset + (UIScreen.main.bounds.height / 4) : UIScreen.main.bounds.height / 4)
            .offset(y: -offset)
            .offset(.named("scroll.main")) { rect in
                offset = rect.minY
                
                let offset = rect.minY + (UIScreen.main.bounds.height / 4)
                
                if offset < 80{
                    if offset > 0{
                        let opacity_value = (80 - offset) / 80
                        
                        self.opacity = Double(opacity_value)
                        
                        return
                    }
                    
                    self.opacity = 1
                } else {
                    self.opacity = 0
                }
            }
    }
}

#Preview {
    GeometryReader { geometry in
        let areas = geometry.safeAreaInsets
        
        ScrollView {
            HeaderView(areas: areas, opacity: .constant(0))
            
            VStack {
                ForEach(0...100, id: \.self) { i in
                    Text("Placeholder \(i)")
                }
            }
            .frame(maxWidth: .infinity)
            .background(.background)
        }
        .coordinateSpace(name: "scroll.main")
        .ignoresSafeArea(.all, edges: .top)
    }
}
