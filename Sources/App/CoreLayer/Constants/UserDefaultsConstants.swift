import UserDefaults
import Foundation
import CoreLayer

@propertyWrapper
public struct DualityUserDefaults<T: Codable> {
    var userDefaults: UserDefault<T>
    
    public var wrappedValue: T {
        get { userDefaults.wrappedValue }
        set { userDefaults.wrappedValue = newValue }
    }
    
    public init(_ key: String, defaultValue: T) {
        self.userDefaults = UserDefault<T>(key, defaultValue: defaultValue, suiteName: GlobalConstants.appGroup)
    }
}

struct GlobalUserDefaults {
    static var didConnectedThroughApp: UserDefault<Bool> = UserDefault<Bool>(GlobalConstants.isConnectedThroughApp, defaultValue: false, suiteName: GlobalConstants.appGroup)
    static var localNetworkWorkStatus: UserDefault<Bool> = UserDefault<Bool>(GlobalConstants.localNetwork, defaultValue: false, suiteName: GlobalConstants.appGroup)
    /// The kill switch: `includeAllNetworks` on the tunnel configuration. Off until it has been tested on devices.
    static var killSwitchEnabled = UserDefault<Bool>(GlobalConstants.killSwitch, defaultValue: false, suiteName: GlobalConstants.appGroup)
    static var countrySelectedUserDefaults = UserDefault<String?>(GlobalConstants.routingExludeCountry, defaultValue: nil, suiteName: GlobalConstants.appGroup)
    static var isFirstLaunchRoutingUserDefaults: UserDefault<Bool> = UserDefault<Bool>(GlobalConstants.isFirstLaunchRouting, defaultValue: true, suiteName: GlobalConstants.appGroup)
    static var ifFirstLaunch = UserDefault<Bool>(GlobalConstants.isFirstLaunch, defaultValue: true, suiteName: GlobalConstants.appGroup)
    static var tunnelProviderErrorStorage = UserDefault<TargetMessage?>(GlobalConstants.targetMessageKey, defaultValue: nil, suiteName: GlobalConstants.appGroup)

    static var userProfileStorage = UserDefault<UserProfile?>(
        GlobalConstants.userProfileKey,
        defaultValue: nil,
        suiteName: GlobalConstants.appGroup
    )
    
    static var referIDStorage = UserDefault<String?>(
        GlobalConstants.refferID,
        defaultValue: nil,
        suiteName: GlobalConstants.appGroup
    )

    static var promoCodeStorage = UserDefault<String?>(
        GlobalConstants.promoCodeID,
        defaultValue: nil,
        suiteName: GlobalConstants.appGroup
    )
}
