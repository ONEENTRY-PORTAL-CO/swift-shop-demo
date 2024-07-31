//
//  AsyncImageView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 31.07.2024.
//

import SwiftUI
import SDWebImageSwiftUI
import Shimmer

struct AsyncImageView: View {
    var url: URL?
    
    @State private var animate = false
    
    private var placeholder: AnyView = .init(Color.clear)
    
    init(url: URL? = nil) {
        self.url = url
    }
    
    var body: some View {
        WebImage(url: url, options: .fromLoaderOnly) { image in
            image.resizable()
        } placeholder: {
            placeholder
        }
        .onSuccess { _, _, _ in
            animate = true
        }
        .animation(.default, value: animate)
        .scaledToFit()
    }
}

extension AsyncImageView {
    func placeholder(@ViewBuilder content: () -> some View) -> Self {
        var view = self
        view.placeholder = .init(content())
        
        return view
    }
    
    func placeholder<Content: View>(_ content: Content) -> Self {
        var view = self
        view.placeholder = .init(content)
        
        return view
    }
}

#Preview {
    AsyncImageView(url: .init(string: "https://sdk-sample.oneentry.cloud/cloud-static/files/project/page/3/image/planet.blue.png"))
        .placeholder(.shimmeringCircle)
        .frame(width: 200, height: 200)
}
