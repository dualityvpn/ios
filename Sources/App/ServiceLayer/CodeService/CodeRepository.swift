//
//  CodeRepository.swift
//  DualityVPN
//

import Foundation
import SubscriptionService

/// Loads the latest Adapty profile, where a voucher's access level shows first
protocol SubscriptionProfileRefresherProtocol: AnyObject {
    @MainActor func refreshProfile() async throws
}

extension SubscriptionService: SubscriptionProfileRefresherProtocol {}

protocol CodeRepositoryProtocol: AnyObject {
    /// Redeems the code as typed, then refreshes the profiles it changes
    func redeem(_ code: String) async throws -> RedeemedCode
}

final class CodeRepository: CodeRepositoryProtocol {

    private let codeService: CodeServiceProtocol
    private let profileRepository: ProfileRepositoryProtocol
    private let subscriptionRefresher: SubscriptionProfileRefresherProtocol

    init(
        codeService: CodeServiceProtocol,
        profileRepository: ProfileRepositoryProtocol,
        subscriptionRefresher: SubscriptionProfileRefresherProtocol
    ) {
        self.codeService = codeService
        self.profileRepository = profileRepository
        self.subscriptionRefresher = subscriptionRefresher
    }

    func redeem(_ code: String) async throws -> RedeemedCode {
        let redeemed = try await codeService.redeem(code)
        await refreshProfiles()
        return redeemed
    }

    /// The backend's answer is not the source of the tier: Adapty is, and the backend profile follows
    /// it through the Adapty webhook. A failed refresh does not undo the redemption, so it is logged.
    private func refreshProfiles() async {
        do {
            try await subscriptionRefresher.refreshProfile()
        } catch {
            logNonFatal("Adapty profile not refreshed after redeeming a code", info: ["error": "\(error)"])
        }
        do {
            try await profileRepository.updateProfile()
            try await profileRepository.updateLimits()
        } catch {
            logNonFatal("Profile not refreshed after redeeming a code", info: ["error": "\(error)"])
        }
    }
}
