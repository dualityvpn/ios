import Foundation

/// Handles execution of error actions
/// Separated from error identification for single responsibility principle
@MainActor
protocol ErrorActionHandlerProtocol {
    /// Handle a specific error action
    /// - Parameter action: The error action to execute
    func handle(action: ErrorAction)

    /// Handle an error model by determining and executing its action
    /// - Parameter error: The error model from API response
    func handle(error: ErrorModel)
}

@MainActor
final class ErrorActionHandler: ErrorActionHandlerProtocol {

    /// Handle a specific error action
    /// - Parameter action: The error action to execute
    func handle(action: ErrorAction) {
        switch action {
        case .showError(let message):
            // Show generic error to user
            // This is intentionally left as a no-op here
            // The caller can still display the error in their UI (e.g., form field)
            break

        case .showTrafficExhaustedPaywall:
            Task { @MainActor in
                await ServicesDI.shared.paywallPresentationService.showTrafficExhaustedPaywall()
            }

        case .showPolicyAcceptance:
            // Direct navigation to policy acceptance page
            DeeplinkExecutor.executeDeeplink(.policyAcceptance)
        }
    }

    /// Handle an error model by determining and executing its action
    /// - Parameter error: The error model from API response
    func handle(error: ErrorModel) {
        // Check if this is a known error with special handling
        if let action = ErrorActionMapping.action(for: error) {
            handle(action: action)
        } else {
            // Default handling for unknown errors
            handle(action: .showError(message: error.localizedDescription))
        }
    }
}
