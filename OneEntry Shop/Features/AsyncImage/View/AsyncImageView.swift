//
//  AsyncImageView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 31.07.2024.
//

import SwiftUI
import SDWebImageSwiftUI
import Shimmer
import os.log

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

struct AsyncImageView: View {
    var url: URL?
    
    @State var image: PlatformImage?
                    
    @StateObject private var manager = ImageManager()
    
    private var placeholder: AnyView = .init(Color.clear)
    private var render: Image.TemplateRenderingMode? = nil
    
    init(url: URL? = nil) {
        self.url = url
    }
    
    var body: some View {
        ZStack {
            if let image {
                configure(image: image)
                    .resizable()
                    .renderingMode(render)
            } else {
                placeholder
            }
        }
        .scaledToFit()
        .onAppear {
            manager.load(url: url)
            manager.setOnFailure { error in
                let logger = Logger(subsystem: "AsyncImageView", category: "main")
                
                logger.error("Fail to load image: \(error.localizedDescription)")
            }
        }
        .onChange(of: url) { _, newState in
            manager.cancel()
            manager.load(url: newState)
        }
        .onChange(of: manager.image) { _, newState in
            withAnimation {
                image = newState
            }
        }
        .onDisappear {
            manager.cancel()
        }
    }
    
    func configure(image: PlatformImage) -> Image {
        // Actual rendering SwiftUI image
        var result: Image
        // NSImage works well with SwiftUI, include Vector and EXIF images.
        #if os(macOS)
        result = Image(nsImage: image)
        #else
        // Fix the SwiftUI.Image rendering issue, like when use EXIF UIImage, the `.aspectRatio` does not works. SwiftUI's Bug :). See #101
        // Always prefers `Image(decorative:scale:)` but not `Image(uiImage:scale:) to avoid bug on `TabbarItem`. See #175
        var cgImage: CGImage?
        // Case 1: Vector Image, draw bitmap image
        if image.sd_isVector {
            // ensure CGImage is nil
            if image.cgImage == nil {
                // draw vector into bitmap with the screen scale (behavior like AppKit)
                #if os(visionOS)
                let scale = UITraitCollection.current.displayScale
                #elseif os(iOS) || os(tvOS) || os(visionOS)
                let scale = UIScreen.main.scale
                #elseif os(watchOS)
                let scale = WKInterfaceDevice.current().screenScale
                #endif
                UIGraphicsBeginImageContextWithOptions(image.size, false, scale)
                image.draw(at: .zero)
                cgImage = UIGraphicsGetImageFromCurrentImageContext()?.cgImage
                UIGraphicsEndImageContext()
            } else {
                cgImage = image.cgImage
            }
        } else {
            // Case 2: EXIF Image and Bitmap Image, prefers CGImage
            cgImage = image.cgImage
        }
        // If we have CGImage, use CGImage based API, else use UIImage based API
        if let cgImage = cgImage {
            let scale = image.scale
            let orientation = image.imageOrientation.toSwiftUI
            result = Image(decorative: cgImage, scale: scale, orientation: orientation)
        } else {
            result = Image(uiImage: image)
        }
        #endif
        
        return result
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
