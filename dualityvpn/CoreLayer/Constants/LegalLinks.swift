//
//  LegalLinks.swift
//  dualityvpn
//

import Foundation

/// Pages of the public website the app links to.
struct LegalLinks: Equatable {
    let termsAndConditionsURL: URL
    let privacyPolicyURL: URL
    let bandwidthPolicyURL: URL

    /// The pages of the public website. The screens need a link even when the environment
    /// file has none.
    static let publicWebsite = LegalLinks(
        termsAndConditionsURL: URL(string: "https://dualityvpn.io/legal/tos")!,
        privacyPolicyURL: URL(string: "https://dualityvpn.io/legal/privacy")!,
        bandwidthPolicyURL: URL(string: "https://dualityvpn.io/legal/bandwidth")!
    )

    init(termsAndConditionsURL: URL, privacyPolicyURL: URL, bandwidthPolicyURL: URL) {
        self.termsAndConditionsURL = termsAndConditionsURL
        self.privacyPolicyURL = privacyPolicyURL
        self.bandwidthPolicyURL = bandwidthPolicyURL
    }

    init(file: EnvironmentFile) throws {
        termsAndConditionsURL = try file.url(.termsAndConditionsURL)
        privacyPolicyURL = try file.url(.privacyPolicyURL)
        bandwidthPolicyURL = try file.url(.bandwidthPolicyURL)
    }
}
