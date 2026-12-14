import Foundation
import CoreLayer

public enum GlobalConstants {    
    enum XTLSLogs {
        public static let xtlsURL = groupContainer.appendingPathComponent("xtls")
        
        public static let errorLogURL = xtlsURL.appendingPathComponent("error.log")
        public static let accessLogURL = xtlsURL.appendingPathComponent("access.log")
        
        // TODO: Fix configuration and put to XTLS URL
        public static let configurationFileURL = groupContainer.appendingPathComponent("leaf_config.json")
    }
    
    public static let networkStoreFileURL = groupContainer.appendingPathComponent("network-store")
    public static let pingStoreFileURL = groupContainer.appendingPathComponent("ping-store")
        
    /// The bundle id of the app (not of the extension this code runs in), and the app group it
    /// shares with its tunnel extension: Info.plist keys set from xcconfig/Identity.xcconfig.
    public static let appBundleID = infoPlistValue("DualityAppBundleID")
    public static let appGroup = infoPlistValue("DualityAppGroup")
    public static let routingExludeCountry = "routing_exlude_country"
    public static let tunnelConfigKey = "tunnel_config_key"
    public static let targetMessageKey = "target_message"
    public static let previousSelectedServer = "previous_selected_server"
    public static let userProfileKey = "user_profile"
    public static let refferID = "reffer_id"
    public static let promoCodeID = "promo_code_id"
    public static let routingRules = "routing_rules"
    public static let isFirstLaunch = "is_first_launch"
    public static let isConnectedThroughApp = "is_connected_through_app"
    public static let localNetwork = "local_network"
    public static let killSwitch = "kill_switch"
    public static let isFirstLaunchRouting = "is_first_launch_routing"
    public static let reviewSuccessfulConnectionCount = "review_successful_connection_count"
    public static let reviewFirstSuccessfulConnectionDate = "review_first_successful_connection_date"
    public static let reviewLastPromptedDate = "review_last_prompted_date"
    
    public static let targetsNotificationName = appBundleID
#if os(iOS)
    public static let tunnelProviderBundle = "\(appBundleID).DualityPacketTunnelProvider"
#elseif os(macOS)
    public static let tunnelProviderBundle = "\(appBundleID).DualityPacketTunnelProviderMac"
#endif
    
    // Static property for groupContainer
    public static let groupContainer: URL = {
        guard let url = FileManager().containerURL(forSecurityApplicationGroupIdentifier: appGroup) else {
            return FileManager.default.temporaryDirectory
        }
        return url
    }()
    
    private static func infoPlistValue(_ key: String) -> String {
        guard let value = Bundle.main.object(forInfoDictionaryKey: key) as? String, !value.isEmpty else {
            preconditionFailure("Info.plist has no \(key): it is set from xcconfig/Identity.xcconfig")
        }
        return value
    }
    
    private static let leafLogFile = "leaf.log"
    private static let configuration = "leaf_config.json"
    
    
    private static let pingPulseFile = "ping-store"
}
