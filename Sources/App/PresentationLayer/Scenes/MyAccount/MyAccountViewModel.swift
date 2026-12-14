import Foundation
import SwiftUI
import SubscriptionService
import Combine
import SwiftUI

@MainActor
final class MyAccountViewModel: ObservableObject {
    
    enum SubscriptionType {
        case free, basic, premium, package
        
        var typeTitle: String {
            switch self {
            case .free:
                return Loc.Account.Subscription.SubscriptionType.free
            case .basic:
                return Loc.Account.Subscription.SubscriptionType.basic
            case .premium:
                return Loc.Common.premium
            case .package:
                return Loc.Common.premium
            }
        }
        var typeDescription: String {
            switch self {
            case .free, .basic, .premium:
                Loc.Account.Subscription.Description.subscriptionPlan
            case .package:
                Loc.Account.Subscription.Description.package
            }
        }
        
        var buttonTitle: String? {
            switch self {
            case .free, .basic, .package:
                return Loc.Account.Subscription.Button.premium
            case .premium:
                return nil
            }
        }
        
        var dateDescription: String? {
            switch self {
            case .free:
                return Loc.Account.Subscription.Description.nextReset
            case .basic, .premium:
                return Loc.Account.Subscription.Description.renewalDate
            case .package:
                return nil
            }
        }
    }
    
    @Published var userProfileData: UserProfile?
    @Published var networkLimits: NetworkLimits?
    @Published var isShowSuccessRestorePurchases: Bool = false
    @Published var subscriptionType: SubscriptionType? = nil
    @Published var isPremiumRouting: Bool = false

    private var subscriptionProfile: SubscriptionProfile?

    private let subscriptionService: SubscriptionService
    private let profileRepository: ProfileRepositoryProtocol
    private let authorisationRepository: AuthorizationRepositoryProtocol
    private var cancellables = [AnyCancellable]()
    init(
        profileRepository: ProfileRepositoryProtocol,
        authorisationRepository: AuthorizationRepositoryProtocol,
        subscriptionService: SubscriptionService
    ) {
        self.profileRepository = profileRepository
        self.authorisationRepository = authorisationRepository
        self.subscriptionService = subscriptionService

        subscriptionService.$subscriptionProfile.sink { [weak self] profile in
            self?.subscriptionProfile = profile
        }.store(in: &cancellables)

        profileRepository.networkLimitsPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] limits in
                guard let self else { return }
                self.networkLimits = limits
                self.subscriptionType = self.getSubscriptionType()
            }.store(in: &cancellables)

        profileRepository.profilePublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] profile in
                guard let self else { return }
                self.userProfileData = profile
                self.subscriptionType = self.getSubscriptionType()
            }.store(in: &cancellables)
    }

    func loadProfile() {
        Task {
            do {
                try await profileRepository.updateProfile()
                try await profileRepository.updateLimits()
                subscriptionType = getSubscriptionType()
            } catch {
                DispatchQueue.main.asyncAfter(deadline: .now() + 5) { [weak self] in
                    self?.loadProfile()
                }
            }
        }
    }
    
    func getRenewalStringInfo() -> String? {
        guard let subscriptionProfile else { return nil }
        
        if subscriptionProfile.isLifeTime {
            return Loc.Subscriptions.Free.lifetimeSubscription
        } else {
            if subscriptionProfile.willRenew {
                return Loc.Subscriptions.Free.renewalDate
            }
            
            return Loc.Subscriptions.Free.activeUntil
        }
        
    }
    
    func getStringSubscriptionData() -> String? {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "d MMM yyyy"
        
        if let data = userProfileData?.subscription.activeUntil {
            return dateFormatter.string(from: data)
        } else {
            return nil
        }
    }
    
    func restorePurchasesTapped() {
        Task {
            do {
                try await subscriptionService.restorePurchase()
                isShowSuccessRestorePurchases = true
            } catch {
                PresentationDI.shared.toastHandler.showAlert(error: error)
            }
        }
    }
    
    func openPremiumView() {
        isPremiumRouting.toggle()
    }
    
    func didLogout() {
        authorisationRepository.logout(force: false)
    }
    
    func didTapDeleteAccount() {
        Task {
            do {
                try await profileRepository.deleteAccount()
                authorisationRepository.logout(force: true)
            } catch {
                PresentationDI.shared.toastHandler.showAlert(error: error)
            }
        }
    }
    
    func getCurrentUsageColor() -> Color {
        guard let networkLimits, let maxUsage = networkLimits.limits.maxUsage else { return Asset.BackgroundColor.blueNew.swiftUIColor }
        let currentUsage = networkLimits.limits.currentUsage
        if Double(currentUsage)/Double(maxUsage) < 0.8 {
            return Asset.BackgroundColor.blueNew.swiftUIColor
        } else {
            return Asset.TextColor.red.swiftUIColor
        }
    }
    
    private func getSubscriptionType() -> SubscriptionType? {
        return .from(profile: userProfileData, networkLimits: networkLimits)
    }
}

extension MyAccountViewModel.SubscriptionType {
    static func from(profile: UserProfile?, networkLimits: NetworkLimits?) -> Self? {
        guard let user = profile else { return nil }
        let subscription = user.subscription
        let maxUsage = networkLimits?.limits.maxUsage
        let isActiveUntil = subscription.activeUntil
        let nextReset = networkLimits?.limits.nextReset

        switch subscription.accessLevel {
        case .premium:
            if isActiveUntil != nil || subscription.isLifetime {
                return .premium
            } else if maxUsage != nil {
                return .package
            }

        case .basic:
            return .basic
        case .none:
            // When access_level_id is null:
            // 1. Premium Subscription (recurring): is_premium=true, next_reset exists
            // 2. Premium Package (one-time): is_premium=true, next_reset=null
            // 3. Free: is_premium=false
            if subscription.isPremium {
                if nextReset != nil {
                    return .premium  // Recurring premium subscription
                } else if maxUsage != nil {
                    return .package  // One-time premium package
                }
            }
            return .free
        }

        return nil
    }
}

