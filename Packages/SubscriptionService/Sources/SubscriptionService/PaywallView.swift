import SwiftUI

#if os(iOS)
import AdaptyUI
#endif

/// A SwiftUI view modifier that wraps AdaptyUI's paywall presentation.
/// Use this to present paywalls without importing AdaptyUI in your main app.
public struct PaywallViewModifier: ViewModifier {
    @ObservedObject var paywallService: PaywallPresentationService

    public init(paywallService: PaywallPresentationService) {
        self.paywallService = paywallService
    }

    public func body(content: Content) -> some View {
        #if os(iOS)
        content
            .paywall(
                isPresented: isPaywallPresented,
                paywallConfiguration: paywallService.paywallConfiguration,
                didPerformAction: { action in
                    switch action {
                    case .close:
                        paywallService.dismissPaywall()
                    case .openURL(let url, _):
                        UIApplication.shared.open(url)
                    case .custom(let id):
                        print("Custom paywall action: \(id)")
                    }
                },
                didFinishPurchase: { _, _ in
                    paywallService.dismissPaywall()
                },
                didFailPurchase: { _, error in
                    print("Purchase failed: \(error)")
                },
                didFinishRestore: { _ in
                    paywallService.dismissPaywall()
                },
                didFailRestore: { error in
                    print("Restore failed: \(error)")
                },
                didFailRendering: { error in
                    print("Paywall rendering failed: \(error)")
                    paywallService.dismissPaywall()
                }
            )
        #else
        // macOS: paywall not supported, just show content
        content
        #endif
    }

    #if os(iOS)
    private var isPaywallPresented: Binding<Bool> {
        Binding(
            get: {
                if case .visible = paywallService.paywallState {
                    return true
                }
                return false
            },
            set: { if !$0 { paywallService.dismissPaywall() } }
        )
    }
    #endif
}

public extension View {
    /// Adds paywall presentation capability to this view.
    /// - Parameter paywallService: The PaywallPresentationService that controls paywall state.
    func subscriptionPaywall(service: PaywallPresentationService) -> some View {
        modifier(PaywallViewModifier(paywallService: service))
    }
}

#if DEBUG && os(iOS)
/// Debug builds: the launch argument `-ShowPaywallQA <placementId>` opens that Adapty placement
/// on launch, without logging in. Used for screenshots of the paywall layouts.
struct PaywallQAModifier: ViewModifier {
    let placementId: String
    let subscriptionService: SubscriptionService
    @StateObject private var paywallService = PaywallPresentationService()

    func body(content: Content) -> some View {
        content
            .subscriptionPaywall(service: paywallService)
            .task {
                do {
                    try await subscriptionService.activateWithoutUser()
                    await paywallService.showQAPaywall(placementId: placementId)
                } catch {
                    print("QA paywall failed: \(error)")
                }
            }
    }
}

public extension View {
    @ViewBuilder
    func paywallQA(subscriptionService: SubscriptionService) -> some View {
        if let placementId = UserDefaults.standard.string(forKey: "ShowPaywallQA") {
            modifier(PaywallQAModifier(placementId: placementId, subscriptionService: subscriptionService))
        } else {
            self
        }
    }
}
#endif
