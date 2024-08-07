//
//  AsyncImageView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 31.07.2024.
//

import SwiftUI
import SDWebImageSwiftUI
import SwiftyBeaver
import Shimmer

struct AsyncImageView: View {
    var url: URL?
                    
    @StateObject private var manager = ImageManager()
    
    private var placeholder: AnyView = .init(Color.clear)
    private var render: Image.TemplateRenderingMode? = nil
    
    init(url: URL? = nil) {
        self.url = url
    }
    
    var body: some View {
        ZStack {
            if let image = manager.image {
                Image(uiImage: image)
                    .resizable()
                    .renderingMode(render)
            } else {
                placeholder
            }
        }
        .scaledToFit()
        .animation(.default, value: manager.image)
        .onAppear {
            manager.load(url: url)
            manager.setOnFailure { error in
                SwiftyBeaver.error("Fail to load image: \(error)")
            }
        }
        .onChange(of: url) { _, _ in
            manager.load(url: url)
        }
        .onDisappear {
            manager.cancel()
        }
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
    
    func renderMode(_ mode: Image.TemplateRenderingMode? = nil) -> Self {
        var view = self
        view.render = mode
        
        return view
    }
}

#Preview {
    AsyncImageView(url: .init(string: "https://sdk-sample.oneentry.cloud/cloud-static/files/project/page/3/image/planet.blue.png"))
        .placeholder(.shimmeringCircle)
        .frame(width: 200, height: 200)
}
