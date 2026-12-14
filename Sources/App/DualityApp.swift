import SwiftUI
import AppsFlyerLib
import SubscriptionService

@main
struct DualityApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    init() {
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
