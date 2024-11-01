//
//  CaptchaView.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 11/1/24.
//

import SwiftUI

struct ReCaptchaViewControllerRepresentable: UIViewControllerRepresentable {
    var recaptcha: ReCaptcha
    var completion: (String) -> Void
    
    func makeUIViewController(context: Context) -> ReCAPTCHAViewController {
        let controller = ReCAPTCHAViewController(
            siteKey: "6Lc8mQwqAAAAAASbSC4ANjN7Rsq-xC63iMX8HWG9",
            url: recaptcha.domain
        )
        controller.view.backgroundColor = .clear
        controller.viewModel.delegate = context.coordinator
        
        return controller
    }
    
    func updateUIViewController(_ uiViewController: ReCAPTCHAViewController, context: Context) {
        
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    final class Coordinator: NSObject, ReCAPTCHAViewModelDelegate {
        var parent: ReCaptchaViewControllerRepresentable
        
        init(_ parent: ReCaptchaViewControllerRepresentable) {
            self.parent = parent
        }
        
        func didSolveCAPTCHA(token: String) {
            parent.completion(token)
        }
    }
}
