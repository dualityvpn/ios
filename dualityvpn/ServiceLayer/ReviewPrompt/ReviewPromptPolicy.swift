import Foundation

/// When the App Store review may be requested. The same rules as the Android app.
struct ReviewPromptPolicy {
    private static let day: TimeInterval = 24 * 60 * 60

    static let requiredSuccessfulConnections = 3
    static let minimumTimeSinceFirstSuccessfulConnection: TimeInterval = 2 * day
    static let minimumIntervalBetweenPrompts: TimeInterval = 90 * day
    /// Lets the connection animation finish before the review sheet appears
    static let promptDelay: TimeInterval = 1.5

    static func shouldPrompt(
        successfulConnectionCount: Int,
        firstSuccessfulConnectionDate: Date?,
        lastPromptedDate: Date?,
        now: Date,
        hadErrorThisSession: Bool
    ) -> Bool {
        guard !hadErrorThisSession else { return false }
        guard successfulConnectionCount >= requiredSuccessfulConnections else { return false }

        guard let firstSuccessfulConnectionDate,
              now.timeIntervalSince(firstSuccessfulConnectionDate) >= minimumTimeSinceFirstSuccessfulConnection else {
            return false
        }

        if let lastPromptedDate, now.timeIntervalSince(lastPromptedDate) < minimumIntervalBetweenPrompts {
            return false
        }

        return true
    }
}
