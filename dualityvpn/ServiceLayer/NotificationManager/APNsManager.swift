#if os(iOS)
import UIKit
#elseif os(macOS)
import AppKit
#endif
import UserNotifications
import CoreLayer

@MainActor
final class APNsManager: NSObject {
    static let shared = APNsManager()

    private override init() {
        super.init()
    }

    // The device token does not depend on the permission, so launch registers without asking for it
    #if os(iOS)
    func registerForNotifications(application: UIApplication) {
        UNUserNotificationCenter.current().delegate = self
        application.registerForRemoteNotifications()
    }
    #elseif os(macOS)
    func registerForNotifications(application: NSApplication) {
        UNUserNotificationCenter.current().delegate = self
        application.registerForRemoteNotifications()
    }
    #endif

    func isAuthorizationUndetermined() async -> Bool {
        await UNUserNotificationCenter.current().notificationSettings().authorizationStatus == .notDetermined
    }

    func requestAuthorization() async {
        #if os(iOS)
        let options: UNAuthorizationOptions = [.alert, .sound, .badge]
        #elseif os(macOS)
        let options: UNAuthorizationOptions = [.alert, .sound]
        #endif
        let granted = (try? await UNUserNotificationCenter.current().requestAuthorization(options: options)) ?? false
        if granted {
            print("✅ Notification authorization granted")
        } else {
            print("❌ Notification authorization denied")
        }
    }

    nonisolated func handleDeviceToken(_ deviceToken: Data) {
        let token = deviceToken.map { String(format: "%02.2hhx", $0) }.joined()
        print("✅ Device token: \(token)")

        Task { @MainActor in
            if ServicesDI.shared.storage.currentAPNsToken != token {
                ServicesDI.shared.storage.currentAPNsToken = token
                
                guard ServicesDI.shared.authorisationRepository.state == .authorized else {
                    return
                }
                do {
                    try await ServicesDI.shared.profileService.updateDevice(token: token)
                    print("✅ Device token uploaded to backend")
                } catch {
                    print("❌ Device token registration failed: \(error)")
                }
            }
        }
    }

    nonisolated func handleRegistrationError(_ error: Error) {
        print("❌ Failed to register for remote notifications: \(error.localizedDescription)")
    }

    func handleRemoteNotification(_ userInfo: [AnyHashable: Any]) async {
        print("📬 Remote notification received")

        let decoder = JSONDecoder()

        do {
            let jsonData = try JSONSerialization.data(withJSONObject: userInfo, options: .prettyPrinted)
            let keyDecodedData = try decoder.decode(RemoteNotificationData<RemoteNotificationKey>.self, from: jsonData)

            let dualityNotificationKey = DualityNotificationKey(rawValue: keyDecodedData.data.key)

            switch dualityNotificationKey {
            case .remoteUpdate:
                let endpointDecodedData = try decoder.decode(RemoteNotificationData<EndpointNotificationKey>.self, from: jsonData)
                URL(string: endpointDecodedData.data.endpoint)
                    .map {
                        defaultEndpoint.wrappedValue = $0
                    }
                NotificationCenter.default.post(name: .endpointUpdate, object: nil)
            case .accountSuspended:
                guard let networkLimits = ServicesDI.shared.profileRepository.networkLimits else {
                    return
                }
                let newNetworkLimits = NetworkLimits(
                    limits: networkLimits.limits,
                    isOnline: networkLimits.isOnline,
                    isSuspended: true
                )
                ServicesDI.shared.profileRepository.networkLimits = newNetworkLimits
            case .limitUpdated:
                try await ServicesDI.shared.profileRepository.updateLimits()
            case .accountUpdated:
                try? await ServicesDI.shared.profileRepository.updateProfile()
                try? await ServicesDI.shared.profileRepository.updateLimits()
            case nil:
                logNonFatal("Unknown remote notification key", info: ["key": keyDecodedData.data.key])
            }
        } catch {
            logNonFatal("error push setup", info: ["Description": error.localizedDescription])
            PresentationDI.shared.toastHandler.showAlert(error: error)
        }
    }
}

extension APNsManager: UNUserNotificationCenterDelegate {
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound])
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async {
        print("User interacted with notification: \(response)")
    }
}
