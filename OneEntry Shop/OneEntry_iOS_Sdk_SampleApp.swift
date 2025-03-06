//
//  OneEntry_iOS_Sdk_SampleApp.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 28.02.2024.
//

import SwiftUI
import TipKit
import os.log
import SDWebImageSVGCoder
import HMToasts

extension View {
    @ViewBuilder
    func configureTips() -> some View {
        self
            .onAppear {
                do {
                    try Tips.configure()
                } catch {
                    let logger = Logger(subsystem: "OneEntry Shop", category: "tips")
                    
                    logger.error("\(error.localizedDescription)")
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
                .initializeToasts()
                .configureTips()
        }
    }
}
