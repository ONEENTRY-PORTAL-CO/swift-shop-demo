//
//  CheckMetaDataPhoto.swift
//  MatrenaKit
//
//  Created by Игорь Чикичев on 21.01.2025.
//

import Foundation
import SwiftUI

public extension UIImage {
    func normalizedImage() -> UIImage {
        if imageOrientation == .up { return self }
        
        UIGraphicsBeginImageContextWithOptions(size, false, scale)
        draw(in: CGRect(x: 0, y: 0, width: size.width, height: size.height))
        let normalizedImage = UIGraphicsGetImageFromCurrentImageContext()!
        UIGraphicsEndImageContext()
        
        return normalizedImage
    }
}
