//
//  AsyncImageView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 31.07.2024.
//

import SwiftUI
import SDWebImageSwiftUI
import Shimmer

@available(iOS 14.0, macOS 11.0, tvOS 14.0, watchOS 7.0, *)
extension PlatformImage.Orientation {
    @inlinable var toSwiftUI: Image.Orientation {
        switch self {
        case .up:
            return .up
        case .upMirrored:
            return .upMirrored
        case .down:
            return .down
        case .downMirrored:
            return .downMirrored
        case .left:
            return .left
        case .leftMirrored:
            return .leftMirrored
        case .right:
            return .right
        case .rightMirrored:
            return .rightMirrored
        @unknown default:
            return .up
        }
    }
}

public struct AsyncImageView: View {
    var url: URL?
                            
    @StateObject var imageVM = ImageViewModel()
    
    private var placeholder: AnyView = .init(Color.clear)
    private var render: Image.TemplateRenderingMode? = nil
    private var _options: SDWebImageOptions = []
    private var onSuccessAction: () -> Void = { }
    private var _onFailure: (Error) -> Void = { _ in }
    
    public init(url: URL? = nil) {
        self.url = url
    }
    
    public var body: some View {
        ZStack {
            if let image = imageVM.image {
                image
                    .resizable()
                    .renderingMode(render)
                    .onAppear(perform: onSuccessAction)
            } else {
                placeholder
            }
        }
        .scaledToFit()
        .onAppear {
            imageVM.load(with: url, options: _options)
        }
        .onChange(of: url) { [weak imageVM] _, newState in
            imageVM?.load(with: newState, options: _options)
        }
    }
}

public extension AsyncImageView {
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
    
    func onSuccess(action: @escaping () -> Void) -> Self {
        var view = self
        view.onSuccessAction = action
        
        return view
    }
    
    func options(_ options: SDWebImageOptions = []) -> Self {
        var view = self
        view._options = options
        
        return view
    }
    
    func onFailure(action: @escaping (Error) -> Void) -> Self {
        var view = self
        view._onFailure = action
        
        return view
    }
}

#Preview {
    AsyncImageView(url: .init(string: "https://sdk-sample.oneentry.cloud/cloud-static/files/project/page/3/image/planet.blue.png"))
        .placeholder(.shimmeringCircle)
        .frame(width: 200, height: 200)
}
