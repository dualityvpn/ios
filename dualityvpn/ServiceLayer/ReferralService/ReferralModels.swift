//
//  ReferralModels.swift
//  DualityVPN
//
//  Created on 2025-10-17.
//

import Foundation

// MARK: - Referral Data Structure

/// Clear structure for referral attribution data
/// Uses only 2 parameters: referrer_id (user referrals) and code (promo codes)
struct ReferralData {
    let referrerId: String?  // User UUID from user referral links
    let promoCode: String?   // Promo code string from marketing campaigns

    var hasReferral: Bool {
        referrerId != nil || promoCode != nil
    }

    var referralValue: String? {
        promoCode ?? referrerId
    }

    init(referrerId: String? = nil, promoCode: String? = nil) {
        self.referrerId = referrerId
        self.promoCode = promoCode
    }
}

// MARK: - NetworkMockable Conformance

extension CreateReferralCodeResponse: NetworkMockable {
    static var networkMock: CreateReferralCodeResponse {
        CreateReferralCodeResponse(
            referralCode: "MOCK123",
            expiresAt: nil,
            maxUses: 10,
            currentUses: 0,
            state: "active",
            activeCodesCount: 1,
            canCreateMore: true
        )
    }
}

extension GetActiveCodesResponse: NetworkMockable {
    static var networkMock: GetActiveCodesResponse {
        GetActiveCodesResponse(
            activeCodes: [
                ReferralCodeInfo(
                    id: "1",
                    code: "MOCK123",
                    state: "active",
                    createdAt: "2025-01-01T00:00:00Z",
                    expiresAt: nil,
                    maxUses: 10,
                    currentUses: 2,
                    isActive: true
                )
            ],
            count: 1,
            maxAllowed: 10
        )
    }
}

extension ApplyReferralCodeResponse: NetworkMockable {
    static var networkMock: ApplyReferralCodeResponse {
        ApplyReferralCodeResponse(
            success: true,
            referrerPackageId: "SMALL",
            referredPackageId: "SMALL",
            referrerId: "referrer-user-id"
        )
    }
}

extension ValidateReferralCodeResponse: NetworkMockable {
    static var networkMock: ValidateReferralCodeResponse {
        ValidateReferralCodeResponse(isValid: true)
    }
}

extension GetDeferredRewardsResponse: NetworkMockable {
    static var networkMock: GetDeferredRewardsResponse {
        GetDeferredRewardsResponse(
            deferredRewards: [
                DeferredReward(
                    uuid: "reward-1",
                    referrerId: "user-1",
                    rewardPackageId: "SMALL",
                    status: "pending",
                    expiresAt: nil,
                    claimedAt: nil,
                    createdAt: "2025-01-01T00:00:00Z"
                )
            ]
        )
    }
}

extension ClaimDeferredRewardResponse: NetworkMockable {
    static var networkMock: ClaimDeferredRewardResponse {
        ClaimDeferredRewardResponse(
            success: true,
            rewardPackageId: "SMALL",
            userId: "user-id"
        )
    }
}

extension GetInvitedUsersResponse: NetworkMockable {
    static var networkMock: GetInvitedUsersResponse {
        GetInvitedUsersResponse(
            invitedUsers: [
                InvitedUserInfo(userId: "user-1", packageId: "SMALL"),
                InvitedUserInfo(userId: "user-2", packageId: "SMALL")
            ],
            deferredRewards: [
                DeferredReward(
                    uuid: "reward-1",
                    referrerId: "current-user",
                    rewardPackageId: "RECURRENT_MEDIUM",
                    status: "pending",
                    expiresAt: nil,
                    claimedAt: nil,
                    createdAt: "2025-01-01T00:00:00Z"
                )
            ]
        )
    }
}

// MARK: - Request Models

struct ApplyReferralCodeRequest: Codable {
    private enum CodingKeys: String, CodingKey {
        case referralCode = "referral_code"
        case referrerUserId = "referrer_user_id"
    }

    let referralCode: String?
    let referrerUserId: String?
}

// MARK: - Response Models

struct ReferralCodeInfo: Codable, Identifiable {
    private enum CodingKeys: String, CodingKey {
        case id, code, state
        case createdAt = "created_at"
        case expiresAt = "expires_at"
        case maxUses = "max_uses"
        case currentUses = "current_uses"
        case isActive = "is_active"
    }

    let id: String
    let code: String
    let state: String
    let createdAt: String
    let expiresAt: String?
    let maxUses: Int
    let currentUses: Int
    let isActive: Bool
}

struct CreateReferralCodeResponse: Codable {
    private enum CodingKeys: String, CodingKey {
        case referralCode = "referral_code"
        case expiresAt = "expires_at"
        case maxUses = "max_uses"
        case currentUses = "current_uses"
        case state
        case activeCodesCount = "active_codes_count"
        case canCreateMore = "can_create_more"
    }

    let referralCode: String
    let expiresAt: String?
    let maxUses: Int
    let currentUses: Int
    let state: String
    let activeCodesCount: Int
    let canCreateMore: Bool
}

struct GetActiveCodesResponse: Codable {
    private enum CodingKeys: String, CodingKey {
        case activeCodes = "active_codes"
        case count
        case maxAllowed = "max_allowed"
    }

    let activeCodes: [ReferralCodeInfo]
    let count: Int
    let maxAllowed: Int
}

struct ApplyReferralCodeResponse: Codable, Equatable {
    private enum CodingKeys: String, CodingKey {
        case success
        case referrerPackageId = "referrer_package_id"
        case referredPackageId = "referred_package_id"
        case referrerId = "referrer_id"
    }

    let success: Bool
    let referrerPackageId: String
    let referredPackageId: String
    let referrerId: String?
}

struct ValidateReferralCodeResponse: Codable {
    private enum CodingKeys: String, CodingKey {
        case isValid = "is_valid"
    }

    let isValid: Bool
}

struct DeferredReward: Codable, Identifiable {
    private enum CodingKeys: String, CodingKey {
        case uuid, status
        case referrerId = "referrer_id"
        case rewardPackageId = "reward_package_id"
        case expiresAt = "expires_at"
        case claimedAt = "claimed_at"
        case createdAt = "created_at"
    }

    let uuid: String
    let referrerId: String
    let rewardPackageId: String
    let status: String
    let expiresAt: String?
    let claimedAt: String?
    let createdAt: String

    var id: String { uuid }
}

struct GetDeferredRewardsResponse: Codable {
    private enum CodingKeys: String, CodingKey {
        case deferredRewards = "deferred_rewards"
    }

    let deferredRewards: [DeferredReward]
}

struct ClaimDeferredRewardResponse: Codable {
    private enum CodingKeys: String, CodingKey {
        case success
        case rewardPackageId = "reward_package_id"
        case userId = "user_id"
    }

    let success: Bool
    let rewardPackageId: String
    let userId: String
}

struct InvitedUserInfo: Codable, Identifiable {
    private enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case packageId = "package_id"
    }

    let userId: String
    let packageId: String

    var id: String { userId }
}

struct GetInvitedUsersResponse: Codable {
    private enum CodingKeys: String, CodingKey {
        case invitedUsers = "invited_users"
        case deferredRewards = "deferred_rewards"
    }

    let invitedUsers: [InvitedUserInfo]
    let deferredRewards: [DeferredReward]
}
