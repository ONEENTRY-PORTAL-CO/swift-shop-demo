//
//  MoreTabRepresentable.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 9/3/24.
//

import SwiftUI

extension View {
    @ViewBuilder
    func hideMoreTab() -> some View {
        self
            .background(MoreTabRepresentable())
    }
}

struct MoreTabRepresentable: UIViewRepresentable {
    func makeUIView(context: Context) -> some UIView {
        let view = UIView(frame: .zero)
        view.backgroundColor = .clear
        
        DispatchQueue.main.async {
            if let controller = view.tabBarController {
                controller.moreNavigationController.navigationBar.isHidden = true
            }
        }
        
        return view
    }
    
    func updateUIView(_ uiView: UIViewType, context: Context) {
        
    }
}

extension UIView {
    var tabBarController: UITabBarController? {
        let controller = sequence(first: self) { item in
            item.next
        }.first { $0 is UITabBarController }
        
        if let controller = controller as? UITabBarController {
            return controller
        }
        
        return nil
    }
}
