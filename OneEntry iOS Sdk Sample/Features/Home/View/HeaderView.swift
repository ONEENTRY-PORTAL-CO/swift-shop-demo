//
//  HeaderView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 11.04.2024.
//

import SwiftUI
import SDWebImageSwiftUI

struct HeaderView: View {
    var title: LocalizedStringKey
    var description: LocalizedStringKey
    var image: URL?
    @Binding var opacity: Double
    
    @State private var offset: CGFloat = 0
    
    var body: some View {
        WebImage(url: image)
            .resizable()
            .scaledToFill()            
            .overlay(alignment: .bottom) {
                HStack {
                    Text(title)
                        .font(.largeTitle)
                        .fontWeight(.medium)
                        .foregroundStyle(.white)
                    
                    Spacer()
                    
                    Text(description)
                        .font(.subheadline)
                        .fontWeight(.light)
                        .frame(maxWidth: 200, alignment: .trailing)
                        .foregroundStyle(.black)
                }
                .padding()
            }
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
    ScrollView {
        HeaderView(
            title: "Catalog",
            description: "Endless posibilities in one system",
            image: .init(string: "https://sdk-sample.oneentry.cloud/cloud-static/files/project/page/11/images/header_light.png"),
            opacity: .constant(0)
        )
        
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
