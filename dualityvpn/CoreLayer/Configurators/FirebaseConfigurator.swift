import Foundation
import FirebaseCore

final class FirebaseConfigurator: AppConfiguratorProtocol {
    private let config: Result<FirebaseConfig, Error>

    init(config: Result<FirebaseConfig, Error>) {
        self.config = config
    }

    /// Firebase is configured from the environment file; the app has no `GoogleService-Info.plist`.
    /// Without the values Firebase stays unconfigured: no crash reports and no sign-in with
    /// Apple or Google.
    func configure() {
        do {
            let config = try config.get()
            let options = FirebaseOptions(googleAppID: config.googleAppID, gcmSenderID: config.gcmSenderID)
            options.apiKey = config.apiKey
            options.projectID = config.projectID
            options.storageBucket = config.storageBucket
            options.clientID = config.clientID

            FirebaseApp.configure(options: options)
        } catch {
            print("Firebase is not configured: \(error)")
            logNonFatal("Firebase is not configured", info: ["error": "\(error)"])
        }
    }
}
