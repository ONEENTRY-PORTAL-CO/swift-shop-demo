//
//  AuthButton.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 19.07.2024.
//

import SwiftUI

struct AuthButton: View {
    var title: LocalizedStringKey
    var image: Image? = nil
    var action: () -> Void
    
    @Namespace private var namespace
    
    private var style: Style = .light
    private var filling: AnyShapeStyle = .init(Color.accent)
    private var loading = false
    
    init(title: LocalizedStringKey, image: Image? = nil, action: @escaping () -> Void) {
        self.title = title
        self.image = image
        self.action = action        
    }
    
    var body: some View {
        ZStack {
            if loading {
                ProgressView()
                    .padding(18)
            } else {
                Button(action: action) {
                    HStack(spacing: 24) {
                        image?
                            .resizable()
                            .fontWeight(.semibold)
                            .scaledToFit()
                            .frame(width: 30, height: 30)
                        
                        Text(title)
                            .font(.title3)
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: loading ? nil : .infinity)
                    .padding(18)
                }
            }
        }
        .background {
            let shape = RoundedRectangle(cornerRadius: 30)
            
            if style == .light {
                shape
                    .strokeBorder(filling, lineWidth: 2)
                    .matchedGeometryEffect(id: "background", in: namespace)
            } else {
                shape
                    .fill(filling)
                    .matchedGeometryEffect(id: "background", in: namespace)
            }
        }
    }
}

extension AuthButton {
    enum Style {
        case light, bold
    }
    
    func fill<S: ShapeStyle>(_ style: S) -> Self {
        var view = self
        view.filling = .init(style)
        
        return view
    }
    
    func weight(_ style: Style) -> Self {
        var view = self
        view.style = style
        
        return view
    }
    
    func loadable(_ loading: Bool = true) -> Self {
        var view = self
        view.loading = loading
        
        return view
    }
}

#Preview("AuthButton", traits: .sizeThatFitsLayout) {
    Group {
        AuthButton(title: "Login With Email", image: .init(systemName: "envelope")) {
            
        }
        .weight(.bold)
        .foregroundStyle(.white)
        
        AuthButton(title: "Login With Phone", image: .init(systemName: "phone")) {
            
        }
        .fill(.yellow)
        .weight(.bold)
        .foregroundStyle(.white)
        
        AuthButton(title: "Login With Email") {
            
        }
        .foregroundStyle(.accent)
    }
    .padding()
}

#Preview("Loadable") {
    @Previewable @State var loading = false
    
    AuthButton(title: "Load") {
        withAnimation {
            loading = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            withAnimation {
                loading = false
            }
        }
    }
    .fill(.accent)
    .weight(.bold)
    .loadable(loading)
    .tint(.white)
    .padding()
}
