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
            .modifier(MoreTabHidingModifier())
    }
}

fileprivate struct MoreTabHidingModifier: ViewModifier {
    @State var hided = false
    
    func body(content: Content) -> some View {
        content
            .overlay {
                if !hided {
                    Color.primary.colorInvert()
                }
            }
            .background {
                if !hided {
                    MoreTabRepresentable {
                        withAnimation(.default.speed(1.5)) {
                            hided = true
                        }
                    }
                }
            }
    }
}

fileprivate struct MoreTabRepresentable: UIViewRepresentable {
    var perform: () -> Void
    
    func makeUIView(context: Context) -> some UIView {
        let view = UIView(frame: .zero)
        view.backgroundColor = .clear
        
        DispatchQueue.main.async { [weak view] in
            if let controller = view?.tabBarController {
                controller.moreNavigationController.navigationBar.isHidden = true
                perform()
            }
        }
        
        return view
    }
    
    func updateUIView(_ uiView: UIViewType, context: Context) { }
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
