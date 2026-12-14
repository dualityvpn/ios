//
//  ReferralService.swift
//  DualityVPN
//
//  Created on 2025-10-17.
//

import Foundation
import CoreLayer
import AppsFlyerLib

protocol ReferralServiceProtocol: AnyObject {
    func applyReferralData(_ referralData: ReferralData) async throws -> ApplyReferralCodeResponse
    func applyReferralCode(_ code: String) async throws -> ApplyReferralCodeResponse // Legacy compatibility
    func validateReferralCode(_ code: String) async throws -> ValidateReferralCodeResponse
    func getDeferredRewards() async throws -> GetDeferredRewardsResponse
    func claimDeferredReward(_ rewardId: String) async throws -> ClaimDeferredRewardResponse
    func getInvitedUsers() async throws -> GetInvitedUsersResponse
    func generateAppsFlyerLink(userID: String, completion: @escaping (Result<String, Error>) -> Void)
}

final class ReferralService: ReferralServiceProtocol {

    private let networkManager: NetworkManager
    private let appsFlyerConfig: Result<AppsFlyerConfig, Error>

    private enum Constants {
        static var applyCode: URL { defaultEndpoint.wrappedValue.version(.v1).appending(path: "referral/apply") }
        static var validateCode: URL { defaultEndpoint.wrappedValue.version(.v1).appending(path: "referral/validate") }
        static var deferredRewards: URL { defaultEndpoint.wrappedValue.version(.v1).appending(path: "referral/deferred_rewards") }
        static var invitedUsers: URL { defaultEndpoint.wrappedValue.version(.v1).appending(path: "referral/invited_users") }
        static func claimReward(_ rewardId: String) -> URL {
            defaultEndpoint.wrappedValue.version(.v1).appending(path: "referral/deferred_rewards/\(rewardId)/claim")
        }
    }

    init(networkManager: NetworkManager, appsFlyerConfig: Result<AppsFlyerConfig, Error>) {
        self.networkManager = networkManager
        self.appsFlyerConfig = appsFlyerConfig
    }

    // MARK: - Backend API Methods

    /// Apply referral data using clean structure
    /// Sends either promo code or referrer ID based on ReferralData structure
    func applyReferralData(_ referralData: ReferralData) async throws -> ApplyReferralCodeResponse {
        let request = ApplyReferralCodeRequest(
            referralCode: referralData.promoCode,
            referrerUserId: referralData.referrerId
        )

        return try await networkManager.executeRequest(
            url: Constants.applyCode.absoluteString,
            method: .post,
            parameters: request,
            encoder: .json
        )
    }

    /// Legacy method for backward compatibility
    /// No UUID validation - backend handles all validation
    func applyReferralCode(_ value: String) async throws -> ApplyReferralCodeResponse {
        // Assume it's a promo code by default (no UUID parsing)
        let request = ApplyReferralCodeRequest(referralCode: value, referrerUserId: nil)

        return try await networkManager.executeRequest(
            url: Constants.applyCode.absoluteString,
            method: .post,
            parameters: request,
            encoder: .json
        )
    }

    func validateReferralCode(_ code: String) async throws -> ValidateReferralCodeResponse {
        return try await networkManager.executeRequest(
            url: Constants.validateCode.absoluteString,
            method: .post,
            parameters: ["referral_code": code],
            encoder: .json
        )
    }

    func getDeferredRewards() async throws -> GetDeferredRewardsResponse {
        return try await networkManager.executeRequest(
            url: Constants.deferredRewards.absoluteString,
            method: .get,
            encoder: .urlEncodedForm
        )
    }

    func claimDeferredReward(_ rewardId: String) async throws -> ClaimDeferredRewardResponse {
        return try await networkManager.executeRequest(
            url: Constants.claimReward(rewardId).absoluteString,
            method: .post,
            encoder: .json
        )
    }

    func getInvitedUsers() async throws -> GetInvitedUsersResponse {
        return try await networkManager.executeRequest(
            url: Constants.invitedUsers.absoluteString,
            method: .get,
            encoder: .urlEncodedForm
        )
    }

    // MARK: - AppsFlyer Integration

    /// Generates a shareable AppsFlyer link for user-to-user referrals
    /// Uses only 'referrer_id' parameter for clean separation from promo codes
    /// - Parameters:
    ///   - userID: The user ID of the referrer (their profile ID)
    ///   - completion: Completion handler with Result containing the generated URL string or error
    func generateAppsFlyerLink(userID: String, completion: @escaping (Result<String, Error>) -> Void) {
        let brandDomain: String
        do {
            brandDomain = try appsFlyerConfig.get().oneLinkDomain
        } catch {
            logNonFatal("Invite link is not available", info: ["error": "\(error)"])
            completion(.failure(error))
            return
        }

        AppsFlyerShareInviteHelper.generateInviteUrl { generator in
            // Use only referrer_id parameter for user referrals
            generator.addParameterValue(userID, forKey: "referrer_id")

            // Set deep link configuration
            generator.addParameterValue("dualityvpn://referral", forKey: "deep_link_value")

            // Set campaign details for user referral tracking
            generator.setCampaign("user_referral")
            generator.setChannel("mobile_share")

            // Set brand domain
            generator.brandDomain = brandDomain
            generator.setReferrerCustomerId(userID)

            return generator
        } completionHandler: { url in
            if let url = url {
                NSLog("[AFSDK] AppsFlyer user referral link generated: \(url.absoluteString)")
                completion(.success(url.absoluteString))
            } else {
                NSLog("[AFSDK] Failed to generate AppsFlyer link")
                let error = NSError(
                    domain: "ReferralService",
                    code: -1,
                    userInfo: [NSLocalizedDescriptionKey: "Failed to generate AppsFlyer link"]
                )
                completion(.failure(error))
            }
        }
    }
}

// MARK: - Errors

enum ReferralServiceError: LocalizedError {
    case invalidCode
    case codeExpired
    case maxUsesReached
    case networkError
    case linkGenerationFailed

    var errorDescription: String? {
        switch self {
        case .invalidCode:
            return "The referral code is invalid"
        case .codeExpired:
            return "The referral code has expired"
        case .maxUsesReached:
            return "The referral code has reached its maximum uses"
        case .networkError:
            return "A network error occurred. Please try again"
        case .linkGenerationFailed:
            return "Failed to generate referral link"
        }
    }
}
