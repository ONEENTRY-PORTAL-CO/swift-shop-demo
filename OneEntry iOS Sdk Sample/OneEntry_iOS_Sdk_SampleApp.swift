//
//  OneEntry_iOS_Sdk_SampleApp.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 28.02.2024.
//

import SwiftUI
import OneEntry
import TipKit
import SwiftyBeaver
import SDWebImageSVGCoder
import HMToasts

extension View {
    @ViewBuilder
    func adjustModelContainer() -> some View {
        self
            .modelContainer(
                for: [
                    Favorite.self
                ]
            )
    }
    
    @ViewBuilder
    func configureTips() -> some View {
        self
            .onAppear {
                do {
                    try Tips.configure()
                } catch {
                    SwiftyBeaver.error(error)
                }
            }
    }
}

@main
struct OneEntry_iOS_Sdk_SampleApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .adjustModelContainer()
                .initializeToasts()
                .configureTips()
        }
    }
}
