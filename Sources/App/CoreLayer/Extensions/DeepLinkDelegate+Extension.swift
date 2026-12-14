import AppsFlyerLib

/// Protocol extension providing shared deep link handling logic for both iOS and macOS
extension DeepLinkDelegate {
    
    /// Handles AppsFlyer deep link resolution for both deferred and direct deep links
    /// Extracts referral data (referrer_id and promo codes) from deep link click events
    func handleDeepLinkResolution(_ result: DeepLinkResult) {
        print("🔗 [DeepLink] Status: \(result.status)")
        
        guard result.status == .found, let deepLink = result.deepLink else {
            print("⚠️ [DeepLink] Deep link not found or not resolved")
            return
        }
        
        print("🔗 [DeepLink] Deep link value: \(deepLink.deeplinkValue ?? "nil")")
        print("🔗 [DeepLink] Click event: \(deepLink.clickEvent)")
        
        // Extract and handle referral code using centralized handler
        ReferralHandler.handleReferral(from: deepLink.clickEvent, source: "DeepLink")
        
        // Note: We do NOT manually open URLs here - AppsFlyer handles routing
        // The deep_link_value is just a route identifier, not a navigation action
    }
}
