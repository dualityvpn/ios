import Foundation

extension ErrorModel {
    /// Determines if this error requires special action handling
    /// Returns true if the error code has an action in ErrorActionMapping
    var requiresSpecialHandling: Bool {
        action != nil
    }

    /// Get the error action for this error model
    /// Returns the mapped action if this is a known error, nil otherwise
    var action: ErrorAction? {
        ErrorActionMapping.action(for: self)
    }
}
