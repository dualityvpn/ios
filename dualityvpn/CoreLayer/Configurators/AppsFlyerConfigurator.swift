import Foundation
import AppsFlyerLib
import CoreLayer
#if os(iOS)
import StoreKit
#endif

protocol AnalyticsEventLoggerProtocol {
    func logEvent(_ name: String, values: [String: Any])
}

final class AppsFlyerConfigurator: NSObject, AppConfiguratorProtocol {

    // Attribution buffering for Adapty integration
    private var bufferedAttribution: [AnyHashable: Any]?
    private var bufferedAppsFlyerId: String?
    private var attributionForwarded = false

    /// Set by the subscriptions configurator once Adapty is active, so attribution that arrives after that is still forwarded
    var onAttributionBuffered: (() -> Void)?

    private let config: Result<AppsFlyerConfig, Error>
    private var isStarted = false

    init(config: Result<AppsFlyerConfig, Error>) {
        self.config = config
    }

    func configure() {
        let config: AppsFlyerConfig
        do {
            config = try self.config.get()
        } catch {
            print("AppsFlyer is not started: \(error)")
            logNonFatal("AppsFlyer is not started", info: ["error": "\(error)"])
            return
        }

        // The app never asks for the tracking permission and never links AppsFlyer data
        // to an account: no advertising identifier, no customer user id.
        AppsFlyerLib.shared().disableAdvertisingIdentifier = true

        AppsFlyerLib.shared().delegate = self
        AppsFlyerLib.shared().appleAppID = config.appleAppID
        AppsFlyerLib.shared().appsFlyerDevKey = config.devKey

        // Debug logs
        AppsFlyerLib.shared().isDebug = BuildConfig.isDebug

        AppsFlyerLib.shared().oneLinkCustomDomains = [config.oneLinkDomain]
        AppsFlyerLib.shared().appInviteOneLinkID = config.oneLinkID

        #if os(iOS)
        // Register for SKAdNetwork attribution (iOS only)
        if #available(iOS 14.5, *) {
            SKAdNetwork.updatePostbackConversionValue(0) { error in
                if let error = error {
                    print("⚠️ [SKAdNetwork] Failed to update conversion value: \(error)")
                } else {
                    print("✅ [SKAdNetwork] Successfully registered for attribution")
                }
            }
        } else if #available(iOS 14.0, *) {
            SKAdNetwork.registerAppForAdNetworkAttribution()
            print("✅ [SKAdNetwork] Registered for attribution (iOS 14.0-14.4)")
        }
        #else
        print("ℹ️ [macOS] SKAdNetwork not available - skipping attribution registration")
        #endif

        AppsFlyerLib.shared().start(completionHandler: { (dictionary, error) in
            if (error != nil){
                print(error ?? "")
                return
            } else {
                print(dictionary ?? "")
                return
            }
        })
        isStarted = true
    }
}

// MARK: - Analytics events

extension AppsFlyerConfigurator: AnalyticsEventLoggerProtocol {
    /// Events are dropped when AppsFlyer is not started (no keys in the environment file)
    func logEvent(_ name: String, values: [String: Any]) {
        guard isStarted else { return }
        AppsFlyerLib.shared().logEvent(name, withValues: values)
    }
}

// MARK: - Centralized Referral Handler

/// Centralized handler for extracting and applying referral codes from AppsFlyer
/// Uses clean structure-based approach with only 2 parameters:
/// - referrer_id: User UUID for user-to-user referrals
/// - code: String for promo codes from marketing campaigns
final class ReferralHandler {

    /// Extract referral data from AppsFlyer attribution
    /// Only extracts 2 parameters: referrer_id and code
    static func extractReferralData(from data: [AnyHashable: Any]) -> ReferralData {
        let referrerId = data["referrer_id"] as? String
        let promoCode = data["code"] as? String

        return ReferralData(referrerId: referrerId, promoCode: promoCode)
    }

    /// Handle referral data extraction, storage, and application
    static func handleReferral(from data: [AnyHashable: Any], source: String) {
        let referralData = extractReferralData(from: data)

        guard referralData.hasReferral else {
            print("ℹ️ [\(source)] No referral data found")
            return
        }

        if let promoCode = referralData.promoCode {
            print("📥 [\(source)] Received promo code: \(promoCode)")
            GlobalUserDefaults.promoCodeStorage.wrappedValue = promoCode
        }

        if let referrerId = referralData.referrerId {
            print("📥 [\(source)] Received user referral: \(referrerId)")
            GlobalUserDefaults.referIDStorage.wrappedValue = referrerId
        }

        // Apply immediately if user is already authenticated
        if ServicesDI.shared.profileRepository.profile.isNotEmpty {
            print("✅ [\(source)] User authenticated, applying referral immediately")
            Task {
                await applyStoredReferralCode()
            }
        } else {
            print("⏳ [\(source)] User not authenticated, referral stored for later")
        }
    }
}

extension AppsFlyerConfigurator: AppsFlyerLibDelegate {
    func onConversionDataSuccess(_ conversionInfo: [AnyHashable: Any]) {
        // Handle install attribution and conversion data
        print("📊 [ConversionData] Success: \(conversionInfo)")

        let string = String(describing: conversionInfo)

        // Extract and handle referral code using centralized handler
        ReferralHandler.handleReferral(from: conversionInfo, source: "ConversionData")

        // Buffer attribution data for Adapty (after referral handling)
        bufferAttributionForAdapty(conversionInfo)

        networkStore.storeMessage(label: "AppsFlyerConfigurator.onConversionDataSuccess", level: .critical, message: string)
    }

    func onConversionDataFail(_ error: Error) {
        print("❌ [ConversionData] Error: \(error.localizedDescription)")
    }

    func onAppOpenAttribution(_ attributionData: [AnyHashable : Any]) {
        // Handle re-engagement attribution (when app is already installed)
        print("🔄 [AppOpenAttribution] Data: \(attributionData)")

        // Extract and handle referral code using centralized handler
        ReferralHandler.handleReferral(from: attributionData, source: "AppOpenAttribution")

        // Buffer attribution data for Adapty (after referral handling)
        bufferAttributionForAdapty(attributionData)
    }

    func onAppOpenAttributionFailure(_ error: any Error) {
        print("❌ [AppOpenAttribution] Error: \(error)")
    }
}

// MARK: - Referral Code Application

/// Applies stored referral data (promo code or user referral)
/// Should be called after successful authentication (login/signup)
func applyStoredReferralCode() async {
    let promoCode = GlobalUserDefaults.promoCodeStorage.wrappedValue
    let referrerId = GlobalUserDefaults.referIDStorage.wrappedValue

    guard promoCode != nil || referrerId != nil else {
        print("ℹ️ No stored referral data to apply")
        return
    }

    guard ServicesDI.shared.profileRepository.profile != nil else {
        print("⚠️ Cannot apply referral: User not authenticated")
        return
    }

    let referralData = ReferralData(referrerId: referrerId, promoCode: promoCode)

    if let promo = referralData.promoCode {
        print("🔄 Applying stored promo code: \(promo)")
    }
    if let referrer = referralData.referrerId {
        print("🔄 Applying stored user referral: \(referrer)")
    }

    do {
        let referralService = ServicesDI.shared.referralService
        let response = try await referralService.applyReferralData(referralData)

        print("✅ Referral applied successfully: \(response)")

        // Clear stored referral data after successful application
        GlobalUserDefaults.promoCodeStorage.wrappedValue = nil
        GlobalUserDefaults.referIDStorage.wrappedValue = nil

        // Refresh profile to get updated traffic limits
        try? await ServicesDI.shared.profileRepository.updateProfile()
        try? await ServicesDI.shared.profileRepository.updateLimits()

        print("✅ Profile and limits refreshed after referral application")
    } catch {
        print("❌ Failed to apply referral: \(error.localizedDescription)")

        // Clear storage after attempt to prevent infinite retries
        // Even on error, the referral code has been "consumed" (attempted)
        GlobalUserDefaults.promoCodeStorage.wrappedValue = nil
        GlobalUserDefaults.referIDStorage.wrappedValue = nil

        print("🗑️ Referral storage cleared after application attempt")
    }
}

// MARK: - Attribution Buffering for Adapty

extension AppsFlyerConfigurator {
    /// Buffer attribution data for forwarding to Adapty
    /// Called after referral handling to avoid interfering with existing logic
    private func bufferAttributionForAdapty(_ data: [AnyHashable: Any]) {
        // Only buffer if not already forwarded
        guard !attributionForwarded else {
            print("ℹ️ [AppsFlyer→Adapty] Attribution already forwarded, skipping buffer")
            return
        }

        // Store the raw attribution data
        bufferedAttribution = data

        // Get and store AppsFlyer ID
        let appsFlyerId = AppsFlyerLib.shared().getAppsFlyerUID()
        bufferedAppsFlyerId = appsFlyerId
        print("📦 [AppsFlyer→Adapty] Buffered attribution with ID: \(appsFlyerId)")
        onAttributionBuffered?()
    }

    /// Get buffered attribution data for forwarding to Adapty
    /// Returns nil if already forwarded or no data buffered
    func getBufferedAttribution() -> (attribution: [AnyHashable: Any], appsFlyerId: String?)? {
        guard !attributionForwarded, let attribution = bufferedAttribution else {
            return nil
        }
        return (attribution, bufferedAppsFlyerId)
    }

    var appsFlyerId: String {
        AppsFlyerLib.shared().getAppsFlyerUID()
    }

    /// Mark attribution as forwarded to prevent duplicate forwarding
    func markAttributionForwarded() {
        attributionForwarded = true
        print("✅ [AppsFlyer→Adapty] Attribution marked as forwarded")
    }
}
