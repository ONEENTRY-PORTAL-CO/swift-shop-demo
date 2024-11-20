//
//  NavigationContent.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 20.03.2024.
//

import SwiftUI

extension View {
    @ViewBuilder
    func navigationContent(title: String) -> some View {
        self
            .modifier(NavigationContent(title: title))
    }
}

fileprivate struct NavigationContent: ViewModifier {
    var title: String
    
    @EnvironmentObject var appModel: AppViewModel
    
    func body(content: Content) -> some View {
        content            
            .disabled(appModel.sideBarActive)
            .opacity(appModel.sideBarActive ? 0 : 1)
            .animation(.default, value: appModel.sideBarActive)
            .navigationTitle(title)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        appModel.sideBarActive.toggle()
                    } label: {
                        Image(systemName: "sidebar.left")
                    }
                }
            }
    }
}
