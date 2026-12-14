//
//  AppsFlyerConfig.swift
//  dualityvpn
//

import Foundation

/// AppsFlyer keys and the OneLink used for invite links.
struct AppsFlyerConfig: Equatable {
    let devKey: String
    let appleAppID: String
    let oneLinkID: String
    let oneLinkDomain: String

    init(file: EnvironmentFile) throws {
        devKey = try file.text(.appsFlyerDevKey)
        appleAppID = try file.text(.appsFlyerAppId)
        oneLinkID = try file.text(.appsFlyerOneLinkId)
        oneLinkDomain = try file.text(.appsFlyerOneLinkDomain)
    }
}
