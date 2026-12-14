import Foundation

#if os(iOS)
import UIKit
#elseif os(macOS)
import AppKit
#endif

extension Notification.Name {
    static let showPolicyAcceptance = Notification.Name("showPolicyAcceptance")
    static let hidePolicyAcceptance = Notification.Name("hidePolicyAcceptance")
}


struct DeeplinkExecutor {
    enum Deeplink: String {
        case openSubscriptions = "dualityvpn://subscriptions"
        case referalLink = "dualityvpn://referal"
        case policyAcceptance = "dualityvpn://policy-acceptance"
    }
    
    static func executeDeeplink(_ deeplink: Deeplink) {
        switch deeplink {
        case .openSubscriptions:
            URL(string: deeplink.rawValue)
#if os(iOS)
                .flatMap { UIApplication.shared.open($0) }
#elseif os(macOS)
                .flatMap(NSWorkspace.shared.open)
#endif
        case .referalLink:
            URL(string: deeplink.rawValue)
#if os(iOS)
                .flatMap { UIApplication.shared.open($0) }
#elseif os(macOS)
                .flatMap(NSWorkspace.shared.open)
#endif
            print("REFERAL")
        case .policyAcceptance:
            // Show policy flow directly instead of URL scheme
            Task { @MainActor in
                // Find the current window's root view and trigger policy presentation
                NotificationCenter.default.post(name: .showPolicyAcceptance, object: nil)
            }
        }


    }
}
