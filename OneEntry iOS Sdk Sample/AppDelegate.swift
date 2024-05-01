//
//  AppDelegate.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 29.02.2024.
//

import UIKit
import OneEntry
import SwiftyBeaver
import SDWebImage
import SDWebImageSVGCoder

final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        let domain = "https://sdk-sample.oneentry.cloud"
        let credential = OneEntryTokenCredential(token: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJuYW1lIjoiaU9TIiwic2VyaWFsTnVtYmVyIjoyLCJpYXQiOjE3MTQ1ODY4NTcsImV4cCI6MTc0NjEyMjg1MH0.-ZyBkGNyWtMrGHlUQ_vbdU5AccO9bLISc7o42BrcPQw")
        
        OneEntryCore.initializeApp(domain, credentials: credential)
        
        // MARK: - Logging init
        let log = SwiftyBeaver.self
        let console = ConsoleDestination()
        let file = FileDestination()
        
        console.format = "$DHH:mm:ss$d $L $M"
        
        log.addDestination(console)
        log.addDestination(file)
        
        // MARK: - Downloading vector images from the network
        SDImageCodersManager.shared.addCoder(SDImageSVGCoder.shared)
        
        return true
    }
}

