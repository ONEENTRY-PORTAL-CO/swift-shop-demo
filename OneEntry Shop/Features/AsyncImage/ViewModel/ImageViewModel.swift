//
//  ImageViewModel.swift
//  MatrenaKit
//
//  Created by Archibbald on 11/24/24.
//

import SwiftUI
import SDWebImageSwiftUI

import Combine

@MainActor
final class ImageViewModel: ObservableObject {
    @Published var image: Image?
    
    private let manager = ImageManager()
    private var cancellable: Set<AnyCancellable> = []
    
    init() {
        manager.objectWillChange
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                guard let self else { return }
                guard let image = manager.image else { return }
                
                withAnimation(.default.speed(1.5)) {
                    self.image = configure(image: image)
                }
            }
            .store(in: &cancellable)
    }
    
    func load(with url: URL?, options: SDWebImageOptions = []) {
        manager.load(url: url, options: options)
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
