//
//  RouterSetupGuide.swift
//  dualityvpn
//

import Foundation

/// The page of the site that tells how to set up a router: the site's address (`website_url` of
/// the environment file) and `path`. The one place the app keeps that path.
struct RouterSetupGuide: Equatable {
    static let path = "router"

    let url: URL

    init(websiteURL: URL) {
        url = websiteURL.appending(path: Self.path)
    }

    init(file: EnvironmentFile) throws {
        self.init(websiteURL: try file.url(.websiteURL))
    }
}
