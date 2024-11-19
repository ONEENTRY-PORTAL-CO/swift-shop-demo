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

extension UNNotification: @unchecked @retroactive Sendable { }
extension UNUserNotificationCenter: @unchecked @retroactive Sendable { }
extension UNNotificationResponse: @unchecked @retroactive Sendable { }

@MainActor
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
        let domain = "https://react-native-course.oneentry.cloud"
        let appToken = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJuYW1lIjoiaU9TX2FwcCIsInNlcmlhbE51bWJlciI6NCwiaWF0IjoxNzI3MDc1NzgwLCJleHAiOjE3NTg2MTE3NjV9.9LHtGiGmPbvoiMDWRS9pMTCs9cxKUPkCFj4xYILSwXA"
        let credential = OneEntryTokenCredential(token: appToken)
        
        OneEntryCore.initializeApp(domain, credentials: credential)
        
        // MARK: - Firebase messaging
        
        FirebaseApp.configure()
        
        Messaging.messaging().delegate = self
        UNUserNotificationCenter.current().delegate = self
        
        Task {
            do {
                try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound])
                
                application.registerForRemoteNotifications()
            } catch {
                SwiftyBeaver.error(error)
            }
        }
        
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
        SwiftyBeaver.info("Notification: \(userInfo)")
        
        return .newData
    }
    
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        return [.badge, .banner, .list, .sound]
    }
    
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        
    }
}

extension AppDelegate: @preconcurrency MessagingDelegate {
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        SwiftyBeaver.info("FCM token: \(fcmToken ?? "(nil)")")
        
        if let fcmToken {
            EventsService.shared
                .registerForPushNotifications(fcm: fcmToken)
        }
    }
}

