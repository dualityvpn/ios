import Foundation

enum PostConnectionPrompt: Equatable {
    case notifications
    case review
    case none
}

struct SystemPromptPolicy {
    /// One system prompt per successful connection: the notification permission goes first, the review waits for a later connection.
    static func promptAfterConnection(
        isNotificationPermissionUndetermined: Bool,
        askedForNotificationsThisSession: Bool,
        shouldPromptReview: Bool
    ) -> PostConnectionPrompt {
        if isNotificationPermissionUndetermined && !askedForNotificationsThisSession {
            return .notifications
        }
        
        return shouldPromptReview ? .review : .none
    }
}
