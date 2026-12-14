//
//  BackendEndpoints.swift
//  dualityvpn
//

import Foundation

/// Backend addresses of the environment the app was built for.
struct BackendEndpoints: Equatable {
    enum Environment: String {
        case prod
        case dev
    }

    let environment: Environment
    let touchEndpoint: URL
    let apiEndpoints: [URL]
    let connectionConfigURL: URL

    init(file: EnvironmentFile) throws {
        guard let environment = Environment(rawValue: try file.text(.env)) else {
            throw EnvironmentFileError.malformed(key: EnvironmentFile.CodingKeys.env.rawValue)
        }

        self.environment = environment
        touchEndpoint = try file.url(.apiTouchEndpoint)
        apiEndpoints = try file.urls(.apiEndpoints)
        connectionConfigURL = try file.url(.connectivityConfigURL)
    }
}
