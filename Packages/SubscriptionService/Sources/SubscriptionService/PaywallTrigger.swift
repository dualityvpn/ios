import Foundation

/// Defines the trigger points where a paywall can be presented.
public enum PaywallTrigger {
    /// Free user taps the Connect button (first connect - onboarding)
    case connectButton

    /// Traffic/data has been exhausted
    case trafficExhausted
}
