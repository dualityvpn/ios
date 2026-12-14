import Foundation

/// Defines actions to take in response to specific errors
enum ErrorAction {
    /// Show a standard error message to the user
    case showError(message: String)

    /// Show traffic exhausted paywall
    case showTrafficExhaustedPaywall

    /// Show policy acceptance flow via deeplink
    case showPolicyAcceptance

    // Future actions can be added here:
    // case retryRequest
    // case logout
    // case contactSupport
}

/// Maps error codes to their corresponding actions
struct ErrorActionMapping {

    /// Defines all error-to-action mappings
    /// Each APIErrorCode is mapped to a closure that takes ErrorModel and returns ErrorAction
    static let mappings: [APIErrorCode: (ErrorModel) -> ErrorAction] = [
        .trafficLimitExceeded: { _ in
            return .showTrafficExhaustedPaywall
        },

        .tosNotAccepted: { _ in
            return .showPolicyAcceptance
        }
    ]

    /// Get the action for a given error model
    /// - Parameter errorModel: The error model from API response
    /// - Returns: ErrorAction if the error code has a mapping, nil for unknown errors
    static func action(for errorModel: ErrorModel) -> ErrorAction? {
        guard let errorCode = APIErrorCode(from: errorModel) else {
            return nil // Unknown error code - fallback to default handling
        }

        return mappings[errorCode]?(errorModel)
    }
}
