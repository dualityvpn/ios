#if os(macOS)

import AppKit
import SwiftUI
import Combine
import AppsFlyerLib
import UserNotifications


extension NSImage {
    func resized(to newSize: NSSize) -> NSImage? {
        let image = NSImage(size: newSize)
        image.lockFocus()
        let context = NSGraphicsContext.current
        context?.imageInterpolation = .high
        self.draw(in: NSRect(origin: .zero, size: newSize),
                  from: NSRect(origin: .zero, size: self.size),
                  operation: .copy,
                  fraction: 1.0)
        image.unlockFocus()
        return image
    }
}

final class DeeplinkStorage: ObservableObject {
    static let shared = DeeplinkStorage()
    
    @Published var receivedURL: URL?
}

@MainActor
class AppDelegate: NSObject, NSApplicationDelegate, @preconcurrency DeepLinkDelegate {
    private var cancellables = [AnyCancellable]()
    private var appConfigurator: AppConfigurator?
    var dualityAppViewModel: DualityAppViewModel?

    @Published var receivedURL = [URL?]()

    func application(_ application: NSApplication, open urls: [URL]) {
        for url in urls {
            DispatchQueue.main.async {
                DeeplinkStorage.shared.receivedURL = url
            }

            // Note: AppsFlyer handleOpen is iOS-only API
            // Deep link resolution happens automatically via DeepLinkDelegate on macOS
        }
    }

    func application(_ application: NSApplication,
                     continue userActivity: NSUserActivity,
                     restorationHandler: @escaping ([any NSUserActivityRestoring]) -> Void) -> Bool {
        print("🔗 [AppDelegate] application:continue:userActivity called")
        print("🔗 [AppDelegate] Activity Type: \(userActivity.activityType)")
        print("🔗 [AppDelegate] Web URL: \(userActivity.webpageURL?.absoluteString ?? "nil")")

        // Universal links are delivered here (e.g., https://<invite link domain>/...)
        guard userActivity.activityType == NSUserActivityTypeBrowsingWeb,
              let url = userActivity.webpageURL else {
            return false
        }

        // Store the URL for SwiftUI handling
        DispatchQueue.main.async {
            DeeplinkStorage.shared.receivedURL = url
        }

        // Use performOnAppAttributionWithURL for macOS (continueUserActivity is iOS-only)
        // This triggers AppsFlyer deep link resolution → didResolveDeepLink() callback
        AppsFlyerLib.shared().performOnAppAttribution(with: url)

        return true
    }

    func didResolveDeepLink(_ result: DeepLinkResult) {
        handleDeepLinkResolution(result)
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        closeDebugWindowIfNeeded()

        // CRITICAL: Set delegates BEFORE initializing AppConfigurator
        // AppConfigurator calls AppsFlyerLib.shared().start()
        AppsFlyerLib.shared().deepLinkDelegate = self
        UNUserNotificationCenter.current().delegate = APNsManager.shared

        // Now initialize AppConfigurator (which will call AppsFlyer.start())
        appConfigurator = AppConfigurator()

        // Register for remote notifications
        APNsManager.shared.registerForNotifications(application: NSApp)

        // The menu bar lays the icon out after launch; check it once it has had time to.
        DispatchQueue.main.asyncAfter(deadline: .now() + .seconds(1)) { [weak self] in
            self?.dualityAppViewModel?.showWindowIfMenuBarIconHidden()
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        guard let dualityAppViewModel else { return true }
        dualityAppViewModel.isMenuPresented = true
        dualityAppViewModel.showWindowIfMenuBarIconHidden()
        return true
    }
    
    func closeDebugWindowIfNeeded() {
        let debugWindows = NSApplication.shared.windows
            .filter { $0.title == "Debug" }
        debugWindows.forEach { $0.close() }
    }
    
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        guard let dualityAppViewModel else { return .terminateCancel}
        if dualityAppViewModel.isReadyForTermination() {
            return .terminateNow
        }
        dualityAppViewModel.showCloseAlert = true
        return .terminateCancel
    }

    // MARK: - APNs Delegate Methods

    func application(_ application: NSApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        APNsManager.shared.handleDeviceToken(deviceToken)
    }

    func application(_ application: NSApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        APNsManager.shared.handleRegistrationError(error)
    }
    
    func application(_ application: NSApplication, didReceiveRemoteNotification userInfo: [String : Any]) {
        Task {
            await APNsManager.shared.handleRemoteNotification(userInfo)
        }
        return
        
    }
}

extension View {
    func onReceiveURL(perform action: @escaping (URL) -> Void) -> some View {
        self.onReceive(DeeplinkStorage.shared.$receivedURL.compactMap { $0 }) { url in
            action(url)
        }
    }
}

#else

import UIKit
import UserNotifications
import CoreLayer
import AppsFlyerLib
import GoogleSignIn
import SubscriptionService


@MainActor
class AppDelegate: NSObject, UIApplicationDelegate, @preconcurrency DeepLinkDelegate {
    var appConfigurator: AppConfigurator?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool
    {
        // Initialize language manager early to apply saved language preference
        _ = ServicesDI.shared.languageManager

        // CRITICAL: Set delegates BEFORE initializing AppConfigurator
        // AppConfigurator calls AppsFlyerLib.shared().start()
        AppsFlyerLib.shared().deepLinkDelegate = self
        UNUserNotificationCenter.current().delegate = APNsManager.shared

        // Now initialize AppConfigurator (which will call AppsFlyer.start())
        appConfigurator = AppConfigurator()

        // Register for notifications
        APNsManager.shared.registerForNotifications(application: application)
        return true
    }

    func didResolveDeepLink(_ result: DeepLinkResult) {
        handleDeepLinkResolution(result)
    }
    
    
    func application(_ app: UIApplication,
                     open url: URL,
                     options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
        print("🔗 [AppDelegate] application:open:url called")
        print("🔗 [AppDelegate] URL: \(url)")
        print("🔗 [AppDelegate] Options: \(options)")

        // Handle Google Sign-In URL
        if GIDSignIn.sharedInstance.handle(url) {
            return true
        }

        // Handle AppsFlyer URL
        AppsFlyerLib.shared().handleOpen(url, options: options)
        return true
    }

    func application(_ application: UIApplication, continue userActivity: NSUserActivity, restorationHandler: @escaping ([any UIUserActivityRestoring]?) -> Void) -> Bool {
        print("🔗 [AppDelegate] application:continue:userActivity called")
        print("🔗 [AppDelegate] Activity Type: \(userActivity.activityType)")
        print("🔗 [AppDelegate] Web URL: \(userActivity.webpageURL?.absoluteString ?? "nil")")

        AppsFlyerLib.shared().continue(userActivity, restorationHandler: nil)
        return true
    }
    

    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        APNsManager.shared.handleDeviceToken(deviceToken)
    }

    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        APNsManager.shared.handleRegistrationError(error)
    }
    
    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable : Any]) async -> UIBackgroundFetchResult {
        await APNsManager.shared.handleRemoteNotification(userInfo)
        return .newData
    }
}
#endif

// MARK: - Shared DeepLinkDelegate Implementation


// MARK: - Shared Types

enum DualityNotificationKey: String {
    case remoteUpdate
    case accountSuspended
    case accountUpdated
    case limitUpdated
}

struct RemoteNotificationData<T: Codable>: Codable {
    let data: T
}

struct RemoteNotificationKey: Codable {
    let key: String
}

struct EndpointNotificationKey: Codable {
    let endpoint: String
}

extension Notification.Name {
    static let endpointUpdate = Notification.Name("remoteUpdate")
}
