import Foundation
import Logger
import FirebaseCrashlytics

/// Sends non-fatal assertions to Crashlytics. The error domain carries the message, so Crashlytics
/// groups them per message, as Sentry did. No user id or email is attached.
final class CrashlyticsNonFatalLogger: AssertionLoggerHandler {
    func log(_ message: String, domain: String, info: [String: Any], file: String, function: String, line: UInt) {
        var userInfo = info
        userInfo[NSLocalizedDescriptionKey] = message
        userInfo["function"] = function
        userInfo["line"] = line

        let error = NSError(domain: "\(domain): \(message)", code: 0, userInfo: userInfo)
        Crashlytics.crashlytics().record(error: error)
    }
}
