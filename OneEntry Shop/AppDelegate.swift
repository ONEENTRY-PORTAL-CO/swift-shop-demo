//
//  AppDelegate.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 29.02.2024.
//

import UIKit
import os.log

import SDWebImage
import SDWebImageSVGCoder

import FirebaseCore
import FirebaseMessaging

import OneEntryShared
import OneEntryCore

extension UNNotification: @unchecked @retroactive Sendable { }
extension UNUserNotificationCenter: @unchecked @retroactive Sendable { }
extension UNNotificationResponse: @unchecked @retroactive Sendable { }

@MainActor
final class AppDelegate: UIResponder, UIApplicationDelegate {
    let logger = Logger(subsystem: "OneEntry Shop", category: "AppDelegate")
    
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil
    ) -> Bool {        
        // MARK: - OneEntry initialization
        let domain = AppConfig.OneEntry.domain
        let appToken = AppConfig.OneEntry.key
        
        OneEntryCore.shared.initialize(host: domain, token: appToken)
        
        // MARK: - Firebase messaging
        
        FirebaseApp.configure()
        
        Messaging.messaging().delegate = self
        UNUserNotificationCenter.current().delegate = self
        
        Task {
            do {
                try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound])
                
                application.registerForRemoteNotifications()
            } catch {
                logger.error("\(error.localizedDescription)")
            }
        }
        
        // Downloading vector images from the network
        SDImageCodersManager.shared.addCoder(SDImageSVGCoder.shared)
        
        return true
    }
}

extension AppDelegate: UNUserNotificationCenterDelegate {
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: any Error) {
        logger.error("Fail to register for remote notifications: \(error)")
    }
    
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        let decodedToken = String(data: deviceToken, encoding: .utf8) ?? "(nil)"
        
        logger.info("APNs token: \(decodedToken)")
        
        Messaging.messaging().setAPNSToken(deviceToken, type: .unknown)
    }
    
    func application(
        _ application: UIApplication,
        didReceiveRemoteNotification userInfo: [AnyHashable : Any]
    ) async -> UIBackgroundFetchResult {
        logger.info("Notification: \(userInfo)")
        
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
        logger.info("FCM token: \(fcmToken ?? "(nil)")")
        
        if let fcmToken {
            EventsService.shared                
                .registerForPushNotifications(fcm: fcmToken)
        }
    }
}

