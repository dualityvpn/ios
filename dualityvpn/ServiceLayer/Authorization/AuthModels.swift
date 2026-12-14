import Foundation


struct SignUpModel: Codable {
    private enum CodingKeys : String, CodingKey {
        case username, password, email, device
        case isAcceptedPrivacyPolicy = "is_accepted_privacy_policy"
        case isAcceptedTos = "is_accepted_tos"
        case isBandwidthAccepted = "is_accepted_bandwidth_policy"
        case firstName = "first_name"
        case lastName = "last_name"
        case referralCode = "referral_code"
        case referrerUserId = "referrer_user_id"
    }

    let username: String
    let password: String
    let email: String
    let isAcceptedPrivacyPolicy: Bool = true
    let isAcceptedTos: Bool = true
    let isBandwidthAccepted: Bool = true
    let firstName: String
    let lastName: String
    let device: DeviceTokenModel
    let referralCode: String?
    let referrerUserId: String?
}


struct SignInModel: Codable {
    let username: String
    let password: String
}

struct RecoverAccountRequestModel: Codable {
    let email: String
}

struct DeviceTokenModel: Codable {
    private enum CodingKeys: String, CodingKey {
        case platform
        case deviceId = "device_id"
    }

    let platform: String
    let deviceId: String
}

struct AcceptPolicyModel: Codable {
    private enum CodingKeys: String, CodingKey {
        case isAcceptedTos = "is_accepted_tos"
        case isAcceptedPrivacyPolicy = "is_accepted_privacy_policy"
        case isBandwidthAccepted = "is_accepted_bandwidth_policy"
    }

    let isAcceptedTos: Bool
    let isAcceptedPrivacyPolicy: Bool
    let isBandwidthAccepted: Bool
}

struct FirebaseLoginModel: Codable {
    private enum CodingKeys: String, CodingKey {
        case idToken = "id_token"
        case fingerprint
        case referralCode = "referral_code"
        case referrerUserId = "referrer_user_id"
    }

    let idToken: String
    let fingerprint: String
    let referralCode: String?
    let referrerUserId: String?
}
