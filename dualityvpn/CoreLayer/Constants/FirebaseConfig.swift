//
//  FirebaseConfig.swift
//  dualityvpn
//

import Foundation

/// The fields of `FirebaseOptions` the app sets. They replace `GoogleService-Info.plist`.
///
/// `init` rejects the values on which the Firebase SDK raises an exception at start-up.
struct FirebaseConfig: Equatable {
    let googleAppID: String
    let gcmSenderID: String
    let apiKey: String
    let projectID: String
    let storageBucket: String
    let clientID: String

    init(file: EnvironmentFile) throws {
        let googleAppID = try file.text(.firebaseAppId)

        // FirebaseApp.configure(options:) raises an exception on an app id of another shape.
        guard googleAppID.range(of: "^1:[0-9]+:ios:[0-9a-fA-F]+$", options: .regularExpression) != nil else {
            throw EnvironmentFileError.malformed(key: EnvironmentFile.CodingKeys.firebaseAppId.rawValue)
        }

        let apiKey = try file.text(.firebaseAPIKey)

        // Firebase Installations raises an exception on a key of another shape:
        // 39 characters, the first one "A", base64url.
        guard apiKey.range(of: "^A[A-Za-z0-9_-]{38}$", options: .regularExpression) != nil else {
            throw EnvironmentFileError.malformed(key: EnvironmentFile.CodingKeys.firebaseAPIKey.rawValue)
        }

        self.googleAppID = googleAppID
        self.apiKey = apiKey
        gcmSenderID = try file.text(.firebaseMessagingSenderId)
        projectID = try file.text(.firebaseProjectId)
        storageBucket = try file.text(.firebaseStorageBucket)
        clientID = try file.text(.firebaseClientId)
    }
}
