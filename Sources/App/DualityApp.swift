import SwiftUI
import AppsFlyerLib
import SubscriptionService
import Logger

@main
struct DualityApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    init() {
        // Created on the main thread before any request can fail and log from another thread:
        // creating it there while the main thread also needs it hangs the launch.
        _ = AssertionLogger.shared
        AppShortcutProvider.updateAppShortcutParameters()
    }
    
    var body: some Scene {
        WindowGroup {
            PresentationDI.shared.applicationCoordinatorView()
                .onOpenURL { url in
                    AppsFlyerLib.shared().handleOpen(url)
                    print(url)
                }
                #if DEBUG
                .paywallQA(subscriptionService: ServicesDI.shared.subscriptionService)
                #endif
        }
    }
}
