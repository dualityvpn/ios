import Foundation

/// Centralized API error codes for the VPN application
/// Maps backend error codes to semantic cases for type-safe handling
enum APIErrorCode: Int {
    // Authentication & Authorization Errors (12xxx)

    /// Traffic limit exceeded - user needs to upgrade subscription
    case trafficLimitExceeded = 12003

    /// Terms of Service not accepted during sign-up
    case tosNotAccepted = 12080

    // Referral and promo codes (13xxx)

    /// Empty code
    case referralCodeRequired = 13201

    /// Unknown referral or promo code
    case invalidReferralCode = 13202

    /// The user's own referral code
    case selfReferral = 13203

    /// Expired, or no uses left
    case referralCodeExpired = 13204

    /// The account was referred before
    case userAlreadyReferred = 13205

    /// The account used a code of the same campaign
    case campaignAlreadyUsed = 13206

    /// A traffic reward while the plan has unlimited traffic
    case rewardUnavailableForUnlimitedTraffic = 13301

    // Voucher keys (15xxx)

    /// Unknown, mistyped or revoked key
    case voucherNotFound = 15001

    /// Redeemed before
    case voucherAlreadyRedeemed = 15002

    /// The key's product is no longer sold; the key stays valid
    case voucherProductGone = 15004

    /// The account holds a subscription; the key stays valid until it ends
    case voucherAccountSubscribed = 15008

    // Future error codes can be added here:
    // case invalidCredentials = 12001
    // case accountSuspended = 12002
    // case subscriptionExpired = 12004

    /// The raw error code value
    var code: Int { rawValue }

    /// Create APIErrorCode from ErrorModel
    /// - Parameter errorModel: The error model from API response
    /// - Returns: APIErrorCode if the error code is known, nil otherwise
    init?(from errorModel: ErrorModel) {
        self.init(rawValue: errorModel.code)
    }
}
