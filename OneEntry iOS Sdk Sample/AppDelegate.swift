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
import FirebaseCore
import FirebaseMessaging
import Logging

final class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil
    ) -> Bool {
        // MARK: - Logging init
        let log = SwiftyBeaver.self
        let console = ConsoleDestination()
        let file = FileDestination()
        
        console.format = "$DHH:mm:ss$d $L $M"
        console.logPrintWay = .logger(subsystem: "main", category: "default")
        
        log.addDestination(console)
        log.addDestination(file)
        
        // MARK: - OneEntry initialization
        let domain = "https://sdk-sample.oneentry.cloud"
        let credential = OneEntryTokenCredential(token: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJuYW1lIjoiaU9TIiwic2VyaWFsTnVtYmVyIjoyLCJpYXQiOjE3MTQ1ODY4NTcsImV4cCI6MTc0NjEyMjg1MH0.-ZyBkGNyWtMrGHlUQ_vbdU5AccO9bLISc7o42BrcPQw")
        
        OneEntryCore.initializeApp(domain, credentials: credential)
        
        // MARK: - Firebase messaging
        
        FirebaseApp.configure()
        
        Messaging.messaging().delegate = self
        UNUserNotificationCenter.current().delegate = self
        
        let authOptions: UNAuthorizationOptions = [.alert, .badge, .sound]
        UNUserNotificationCenter.current().requestAuthorization(options: authOptions) { _, error in
            if let error {
                SwiftyBeaver.error(error)
            }
        }
        
        application.registerForRemoteNotifications()
        
        // Downloading vector images from the network
        SDImageCodersManager.shared.addCoder(SDImageSVGCoder.shared)
        
        return true
    }
}

extension AppDelegate: UNUserNotificationCenterDelegate {
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: any Error) {
        SwiftyBeaver.error("Fail to register for remote notifications: \(error)")
    }
    
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        SwiftyBeaver.info("APNs token: " + (String(data: deviceToken, encoding: .utf8) ?? "(nil)"))
        
        Messaging.messaging().setAPNSToken(deviceToken, type: .unknown)
    }
    
    func application(
        _ application: UIApplication,
        didReceiveRemoteNotification userInfo: [AnyHashable : Any]
    ) async -> UIBackgroundFetchResult {
        
        return .newData
    }
}

extension AppDelegate: @preconcurrency MessagingDelegate {
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        SwiftyBeaver.info("FCM token: \(fcmToken ?? "(nil)")")
    }
}

