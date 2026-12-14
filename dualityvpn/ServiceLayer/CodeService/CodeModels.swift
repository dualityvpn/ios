//
//  CodeModels.swift
//  DualityVPN
//

import Foundation
import Alamofire

// MARK: - Request

struct RedeemCodeRequest: Codable {
    /// The code as the user typed it: the backend tells a voucher key from a referral or promo code
    let code: String
}

// MARK: - Response

struct RedeemCodeResponse: Codable {
    let redeemed: RedeemedCode
}

/// What a typed code turned out to be, by the `kind` the backend answers
enum RedeemedCode: Codable, Equatable {
    case voucher(VoucherRedeemed)
    case referral(ApplyReferralCodeResponse)

    private enum CodingKeys: String, CodingKey {
        case kind
    }

    private enum Kind: String, Codable {
        case voucher
        case referral
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        switch try container.decode(Kind.self, forKey: .kind) {
        case .voucher:
            self = .voucher(try VoucherRedeemed(from: decoder))
        case .referral:
            self = .referral(try ApplyReferralCodeResponse(from: decoder))
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .voucher(let voucher):
            try container.encode(Kind.voucher, forKey: .kind)
            try voucher.encode(to: encoder)
        case .referral(let referral):
            try container.encode(Kind.referral, forKey: .kind)
            try referral.encode(to: encoder)
        }
    }
}

/// A redeemed voucher key: the subscription it gave. The tier itself reaches the profile through the
/// Adapty webhook, so the app refreshes the profile rather than trusting this answer alone.
struct VoucherRedeemed: Codable, Equatable {
    private enum CodingKeys: String, CodingKey {
        case productId = "product_id"
        case accessLevel = "access_level"
        case periodMonths = "period_months"
        case accessUntil = "access_until"
    }

    let productId: String
    let accessLevel: String
    let periodMonths: Int
    let accessUntil: Date

    init(productId: String, accessLevel: String, periodMonths: Int, accessUntil: Date) {
        self.productId = productId
        self.accessLevel = accessLevel
        self.periodMonths = periodMonths
        self.accessUntil = accessUntil
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        productId = try container.decode(String.self, forKey: .productId)
        accessLevel = try container.decode(String.self, forKey: .accessLevel)
        periodMonths = try container.decode(Int.self, forKey: .periodMonths)
        let accessUntilText = try container.decode(String.self, forKey: .accessUntil)
        guard let accessUntil = Date.backendTimestamp(accessUntilText) else {
            throw DecodingError.dataCorruptedError(
                forKey: .accessUntil,
                in: container,
                debugDescription: "Not an ISO 8601 timestamp: \(accessUntilText)"
            )
        }
        self.accessUntil = accessUntil
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(productId, forKey: .productId)
        try container.encode(accessLevel, forKey: .accessLevel)
        try container.encode(periodMonths, forKey: .periodMonths)
        try container.encode(accessUntil.ISO8601Format(), forKey: .accessUntil)
    }
}

private extension Date {
    /// `access_until` as pydantic writes it: with or without fractional seconds, with a zone or naive UTC
    static func backendTimestamp(_ text: String) -> Date? {
        let withZone = [
            Date.ISO8601FormatStyle(includingFractionalSeconds: true),
            Date.ISO8601FormatStyle(includingFractionalSeconds: false)
        ]
        for style in withZone {
            if let date = try? style.parse(text) {
                return date
            }
        }
        return withZone.lazy.compactMap { try? $0.parse(text + "Z") }.first
    }
}

// MARK: - Refusals

/// The refusals of `POST /v1/code/redeem` the user can act on, converted once from the backend's
/// error at the service boundary
enum CodeRedeemError: Error, Equatable {
    case notFound
    case alreadyRedeemed
    case unavailable
    /// The account holds a subscription: the key stays valid and can be redeemed once it ends
    case activeSubscription
    case tooManyAttempts
    case ownCode
    case expired
    case alreadyUsed
    case unlimitedTraffic

    /// The refusal `error` stands for, or nil for any other failure (network, server)
    init?(_ error: Error) {
        if let afError = error as? AFError, afError.responseCode == 429 {
            self = .tooManyAttempts
            return
        }
        guard let errorModel = error as? ErrorModel, let code = APIErrorCode(from: errorModel) else {
            return nil
        }
        switch code {
        case .voucherNotFound, .referralCodeRequired, .invalidReferralCode:
            self = .notFound
        case .voucherAlreadyRedeemed:
            self = .alreadyRedeemed
        case .voucherProductGone:
            self = .unavailable
        case .voucherAccountSubscribed:
            self = .activeSubscription
        case .selfReferral:
            self = .ownCode
        case .referralCodeExpired:
            self = .expired
        case .userAlreadyReferred, .campaignAlreadyUsed:
            self = .alreadyUsed
        case .rewardUnavailableForUnlimitedTraffic:
            self = .unlimitedTraffic
        case .trafficLimitExceeded, .tosNotAccepted:
            return nil
        }
    }
}

// MARK: - NetworkMockable Conformance

extension RedeemCodeResponse: NetworkMockable {
    static var networkMock: RedeemCodeResponse {
        RedeemCodeResponse(redeemed: .referral(.networkMock))
    }
}
