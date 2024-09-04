//
//  TabBarVisibility.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 9/4/24.
//

import SwiftUI

extension Notification.Name {
    static let tabBarVisibilityChanged = Notification.Name("tabBarVisibilityChanged")
}

extension View {
    @ViewBuilder
    func tabBarVisible(_ isVisible: Bool) -> some View {
        self
            .onAppear {
                NotificationCenter.default
                    .post(name: .tabBarVisibilityChanged, object: isVisible)
            }
            .onDisappear {
                NotificationCenter.default
                    .post(name: .tabBarVisibilityChanged, object: !isVisible)
            }
    }
}
