//
//  EnvironmentFile.swift
//  dualityvpn
//

import Foundation

enum EnvironmentFileError: Error, Equatable {
    /// The app bundle has no environment file.
    case fileNotFound(name: String)
    /// The file is not a JSON object.
    case notReadable(name: String)
    /// The key is absent, empty or not a string.
    case missing(key: String)
    /// The value is not what the key holds, for example not a URL.
    case malformed(key: String)
}

/// The environment file of the build: a flat JSON object of strings, bundled as
/// `AppEnvironment.json` by `scripts/bundle_env.sh`. The Android app uses the same keys.
///
/// Decoding never fails on a single key. A value is checked when a typed part asks for it
/// (`BackendEndpoints`, `FirebaseConfig` and the others), which is where a missing key is reported.
struct EnvironmentFile: Decodable {
    enum CodingKeys: String, CodingKey, CaseIterable {
        case env
        case websiteURL = "website_url"
        case termsAndConditionsURL = "terms_and_conditions_url"
        case privacyPolicyURL = "privacy_policy_url"
        case bandwidthPolicyURL = "bandwidth_policy_url"
        case vpnPrivacyPolicyURL = "vpn_privacy_policy_url"
        case appStoreURL = "app_store_url"
        case apiTouchEndpoint = "api_touch_endpoint"
        case apiEndpoints = "api_endpoints"
        case connectivityConfigURL = "connectivity_config_url"
        case encryptionPassword = "encryption_password"
        case encryptionSalt = "encryption_salt"
        case encryptionIV = "encryption_iv"
        case adaptyAPIKey = "adapty_api_key"
        case adaptyPlacementsIds = "adapty_placements_ids"
        case appsFlyerDevKey = "appsflyer_dev_key"
        case appsFlyerOneLinkId = "appsflyer_one_link_id"
        case appsFlyerOneLinkDomain = "appsflyer_one_link_domain"
        case appsFlyerAppId = "appsflyer_app_id"
        case firebaseAPIKey = "firebase_api_key"
        case firebaseAppId = "firebase_app_id"
        case firebaseMessagingSenderId = "firebase_messaging_sender_id"
        case firebaseProjectId = "firebase_project_id"
        case firebaseStorageBucket = "firebase_storage_bucket"
        case firebaseClientId = "firebase_client_id"
        case firebaseReversedClientId = "firebase_reversed_client_id"
    }

    static let resourceName = "AppEnvironment"

    private let values: [String: String]

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        var values = [String: String]()

        for key in CodingKeys.allCases {
            values[key.rawValue] = try? container.decodeIfPresent(String.self, forKey: key)
        }

        self.values = values
    }

    init(bundle: Bundle) throws {
        guard let url = bundle.url(forResource: Self.resourceName, withExtension: "json") else {
            throw EnvironmentFileError.fileNotFound(name: Self.resourceName)
        }

        do {
            self = try JSONDecoder().decode(EnvironmentFile.self, from: Data(contentsOf: url))
        } catch {
            throw EnvironmentFileError.notReadable(name: Self.resourceName)
        }
    }

    func text(_ key: CodingKeys) throws -> String {
        guard let text = values[key.rawValue], !text.isEmpty else {
            throw EnvironmentFileError.missing(key: key.rawValue)
        }

        return text
    }

    /// The items of a value separated by commas or spaces (both apps read the same files).
    func list(_ key: CodingKeys) throws -> [String] {
        let items = try text(key)
            .split(whereSeparator: { $0 == "," || $0.isWhitespace })
            .map(String.init)

        guard !items.isEmpty else {
            throw EnvironmentFileError.malformed(key: key.rawValue)
        }

        return items
    }

    func url(_ key: CodingKeys) throws -> URL {
        try Self.url(from: try text(key), key: key)
    }

    /// The URLs of a comma-separated value, in the order they are written.
    func urls(_ key: CodingKeys) throws -> [URL] {
        try list(key).map { try Self.url(from: $0, key: key) }
    }

    private static func url(from text: String, key: CodingKeys) throws -> URL {
        guard let url = URL(string: text), url.scheme != nil, url.host != nil else {
            throw EnvironmentFileError.malformed(key: key.rawValue)
        }

        return url
    }
}
