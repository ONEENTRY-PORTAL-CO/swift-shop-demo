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
}

@main
struct OneEntry_iOS_Sdk_SampleApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    
    init() {
        do {
            try setupTips()
        } catch {
            print("Error initializing tips: \(error)")
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .adjustModelContainer()
                .initializeToasts()
        }
    }
}

private extension OneEntry_iOS_Sdk_SampleApp {
    // Various way to override tip eligibility for testing.
    // Note: These must be called before `Tips.configure()`.
    func setupTips() throws {
        // Show all defined tips in the app.
        // Tips.showAllTipsForTesting()

        // Show some tips, but not all.
        // Tips.showTipsForTesting([tip1, tip2, tip3])

        // Hide all tips defined in the app.
        // Tips.hideAllTipsForTesting()

        // Purge all TipKit-related data.
        try Tips.resetDatastore()

        // Configure and load all tips in the app.
        try Tips.configure()
    }
}
