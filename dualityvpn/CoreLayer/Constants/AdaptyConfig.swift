//
//  AdaptyConfig.swift
//  dualityvpn
//

import Foundation

/// Adapty public SDK key and the placements whose products the app loads.
struct AdaptyConfig: Equatable {
    let publicAPIKey: String
    let placementsIds: [String]

    init(file: EnvironmentFile) throws {
        publicAPIKey = try file.text(.adaptyAPIKey)
        placementsIds = try file.list(.adaptyPlacementsIds)
    }
}
