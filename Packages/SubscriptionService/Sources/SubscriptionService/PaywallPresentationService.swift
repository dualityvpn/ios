import Foundation
import Adapty
import Combine

#if os(iOS)
import AdaptyUI
#endif

/// State of paywall presentation
public enum PaywallState {
    case hidden
    #if os(iOS)
    case visible(configuration: AdaptyUI.PaywallConfiguration, trigger: PaywallTrigger)
    #endif
}

/// Service responsible for orchestrating paywall presentation logic.
///
/// Shows onboarding paywall on first connect attempt.
/// Shows traffic exhausted paywall when data runs out.
/// VPN auto-connects after onboarding paywall dismissal.
@MainActor
public class PaywallPresentationService: ObservableObject {
    @Published public var paywallState: PaywallState = .hidden

    private static let onboardingShownKey = "paywall_onboarding_shown"

    /// Callback triggered when paywall is dismissed - used to auto-connect
    public var onPaywallDismissed: (() -> Void)?

    public init() {}

    #if os(iOS)
    /// Returns the paywall configuration if currently visible
    public var paywallConfiguration: AdaptyUI.PaywallConfiguration? {
        if case .visible(let config, _) = paywallState {
            return config
        }
        return nil
    }
    #endif

    /// Called when user taps Connect.
    /// Returns true if can connect immediately.
    /// Returns false if onboarding paywall will be shown (connect happens after dismissal).
    public func canPerformConnect() async -> Bool {
        #if os(iOS)
        // First connect attempt ever - show onboarding paywall
        let hasShownOnboarding = UserDefaults.standard.bool(forKey: Self.onboardingShownKey)
        if !hasShownOnboarding {
            UserDefaults.standard.set(true, forKey: Self.onboardingShownKey)
            print("Showing onboarding paywall - first connect")

            if let config = await loadPaywallConfiguration(placement: .onboarding) {
                paywallState = .visible(configuration: config, trigger: .connectButton)
                return false
            }
            // Failed to load - allow connection
            print("Onboarding paywall failed to show - allowing connection")
            return true
        }

        // Subsequent connects - allow directly
        return true
        #else
        // macOS: no paywall support, always allow connection
        return true
        #endif
    }

    /// Called when paywall is dismissed (close, purchase, restore, or error)
    public func dismissPaywall() {
        #if os(iOS)
        let shouldAutoConnect: Bool
        if case .visible(_, let trigger) = paywallState {
            // Only auto-connect after onboarding paywall, not after traffic exhausted
            shouldAutoConnect = trigger == .connectButton
        } else {
            shouldAutoConnect = false
        }
        paywallState = .hidden
        if shouldAutoConnect {
            onPaywallDismissed?()
        }
        #else
        paywallState = .hidden
        onPaywallDismissed?()
        #endif
    }

    #if os(iOS)
    /// Shows paywall when traffic is exhausted
    public func showTrafficExhaustedPaywall() async {
        print("Showing traffic exhausted paywall")
        if let config = await loadPaywallConfiguration(placement: .trafficOut) {
            paywallState = .visible(configuration: config, trigger: .trafficExhausted)
        }
    }

    #if DEBUG
    /// Shows any Adapty placement, with the tags of the config placement of the same id (onboarding otherwise).
    public func showQAPaywall(placementId: String) async {
        let placement = DualityConfig.Paywall.Placement(rawValue: placementId) ?? .onboarding
        if let config = await loadPaywallConfiguration(placementId: placementId, tagsOf: placement) {
            paywallState = .visible(configuration: config, trigger: .trafficExhausted)
        }
    }
    #endif

    private func loadPaywallConfiguration(placement: DualityConfig.Paywall.Placement) async -> AdaptyUI.PaywallConfiguration? {
        await loadPaywallConfiguration(placementId: placement.rawValue, tagsOf: placement)
    }

    /// Loads paywall configuration from Adapty, with the custom tags filled from duality-config
    private func loadPaywallConfiguration(
        placementId: String,
        tagsOf placement: DualityConfig.Paywall.Placement
    ) async -> AdaptyUI.PaywallConfiguration? {
        do {
            // The paywall texts are localized in Adapty; ask for the language the app runs in
            let locale = Bundle.main.preferredLocalizations.first
            let paywall = try await Adapty.getPaywall(placementId: placementId, locale: locale)
            print("🔍 Paywall fetched for \(placementId): \(paywall.name)")
            let products = try? await Adapty.getPaywallProducts(paywall: paywall)
            let tags = PaywallTags.replacements(
                for: placement,
                products: PaywallTags.tagProducts(from: products ?? [])
            )
            return try await AdaptyUI.getPaywallConfiguration(
                forPaywall: paywall,
                products: products,
                tagResolver: tags
            )
        } catch {
            print("Failed to load paywall configuration for \(placementId): \(error)")
            return nil
        }
    }
    #else
    /// macOS: no paywall support
    public func showTrafficExhaustedPaywall() async {}
    #endif
}
