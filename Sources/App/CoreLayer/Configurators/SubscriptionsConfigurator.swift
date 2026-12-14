import Foundation
import SubscriptionService
import Combine

private struct ProfileSubscription: Equatable {
    let id: String
}

final class SubscriptionsConfigurator: AppConfiguratorProtocol {
    let subscriptionService: SubscriptionService
    let profileRepository: ProfileRepositoryProtocol
    
    private var cancellables = [AnyCancellable]()
    
    init(
        subscriptionService: SubscriptionService,
        profileRepository: ProfileRepositoryProtocol
    ) {
        self.subscriptionService = subscriptionService
        self.profileRepository = profileRepository
        
        profileRepository
            .profilePublisher
            .removeDuplicates()
            .compactMap { $0 }
            .map { ProfileSubscription(id: $0.userID) }
            .sink { info in
                Task {
                    do {
                        try await subscriptionService.activate(userID: info.id)
                        await subscriptionService.initializeUser(userID: info.id)

                        let appsFlyerConfigurator = ServicesDI.shared.appsFlyerConfigurator
                        try? await subscriptionService.setAppsFlyerId(appsFlyerConfigurator.appsFlyerId)

                        // Forward AppsFlyer attribution now, or when it arrives
                        appsFlyerConfigurator.onAttributionBuffered = {
                            Task { await forwardAppsFlyerAttribution(subscriptionService: subscriptionService) }
                        }
                        await forwardAppsFlyerAttribution(subscriptionService: subscriptionService)
                    } catch {
                        logError(message: "error configure subscription", error: error)
                    }
                }
            }.store(in: &cancellables)
    }
    
    func configure() {

    }
}

// MARK: - AppsFlyer Attribution Forwarding

/// Forward buffered AppsFlyer attribution to Adapty
private func forwardAppsFlyerAttribution(subscriptionService: SubscriptionService) async {
    guard let data = ServicesDI.shared.appsFlyerConfigurator.getBufferedAttribution() else {
        print("ℹ️ [AppsFlyer→Adapty] No buffered data to forward")
        return
    }

    do {
        // Update attribution data with AppsFlyer ID as networkUserId
        try await subscriptionService.updateAppsFlyerAttribution(data.attribution, appsFlyerId: data.appsFlyerId)

        if let appsFlyerId = data.appsFlyerId {
            print("✅ [AppsFlyer→Adapty] Attribution forwarded with ID: \(appsFlyerId)")
        } else {
            print("✅ [AppsFlyer→Adapty] Attribution forwarded (no ID)")
        }

        // Mark as forwarded to prevent duplicates
        ServicesDI.shared.appsFlyerConfigurator.markAttributionForwarded()
    } catch {
        print("❌ [AppsFlyer→Adapty] Failed to forward attribution: \(error)")
        // Mark as forwarded anyway to prevent retry loops
        ServicesDI.shared.appsFlyerConfigurator.markAttributionForwarded()
    }
}
