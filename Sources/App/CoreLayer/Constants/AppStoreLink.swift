//
//  AppStoreLink.swift
//  dualityvpn
//

import Foundation

/// The App Store page the update prompt opens.
struct AppStoreLink: Equatable {
    let url: URL

    init(file: EnvironmentFile) throws {
        url = try file.url(.appStoreURL)
    }
}
