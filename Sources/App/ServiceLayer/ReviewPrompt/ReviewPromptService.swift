import Foundation
import StoreKit
#if os(iOS)
import UIKit
#elseif os(macOS)
import AppKit
#endif

extension GlobalUserDefaults {
    static var reviewSuccessfulConnectionCount = DualityUserDefaults<Int>(
        GlobalConstants.reviewSuccessfulConnectionCount, defaultValue: 0
    )
    static var reviewFirstSuccessfulConnectionDate = DualityUserDefaults<Date?>(
        GlobalConstants.reviewFirstSuccessfulConnectionDate, defaultValue: nil
    )
    static var reviewLastPromptedDate = DualityUserDefaults<Date?>(
        GlobalConstants.reviewLastPromptedDate, defaultValue: nil
    )
}

@MainActor
protocol ReviewPromptServiceProtocol {
    func connectionSucceeded()
    func connectionFailed()
}

@MainActor
final class ReviewPromptService: ReviewPromptServiceProtocol {
    private static let reviewPromptRequestedEvent = "review_prompt_requested"

    private let analytics: AnalyticsEventLoggerProtocol
    private let now: () -> Date

    private var hadErrorThisSession = false
    private var askedForNotificationsThisSession = false
    private var promptTask: Task<Void, Never>?

    nonisolated init(analytics: AnalyticsEventLoggerProtocol, now: @escaping () -> Date = Date.init) {
        self.analytics = analytics
        self.now = now
    }

    /// Called after a connection the user started from the app, never for one restored by the system or a shortcut
    func connectionSucceeded() {
        GlobalUserDefaults.reviewSuccessfulConnectionCount.wrappedValue += 1
        if GlobalUserDefaults.reviewFirstSuccessfulConnectionDate.wrappedValue == nil {
            GlobalUserDefaults.reviewFirstSuccessfulConnectionDate.wrappedValue = now()
        }

        promptTask?.cancel()
        promptTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(ReviewPromptPolicy.promptDelay * 1_000_000_000))
            guard !Task.isCancelled else { return }
            await self?.presentPromptIfNeeded()
        }
    }

    func connectionFailed() {
        hadErrorThisSession = true
        promptTask?.cancel()
    }

    private var shouldPrompt: Bool {
        ReviewPromptPolicy.shouldPrompt(
            successfulConnectionCount: GlobalUserDefaults.reviewSuccessfulConnectionCount.wrappedValue,
            firstSuccessfulConnectionDate: GlobalUserDefaults.reviewFirstSuccessfulConnectionDate.wrappedValue,
            lastPromptedDate: GlobalUserDefaults.reviewLastPromptedDate.wrappedValue,
            now: now(),
            hadErrorThisSession: hadErrorThisSession
        )
    }

    private func presentPromptIfNeeded() async {
        let isNotificationPermissionUndetermined = await APNsManager.shared.isAuthorizationUndetermined()
        guard !Task.isCancelled, VPNInteractor.shared.connectionStatus.isConnected else { return }

#if os(iOS)
        let scene = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }
        guard let scene else { return }
#elseif os(macOS)
        guard NSApplication.shared.isActive else { return }
#endif

        let prompt = SystemPromptPolicy.promptAfterConnection(
            isNotificationPermissionUndetermined: isNotificationPermissionUndetermined,
            askedForNotificationsThisSession: askedForNotificationsThisSession,
            shouldPromptReview: shouldPrompt
        )

        switch prompt {
        case .notifications:
            askedForNotificationsThisSession = true
            await APNsManager.shared.requestAuthorization()
        case .review:
#if os(iOS)
            AppStore.requestReview(in: scene)
#elseif os(macOS)
            SKStoreReviewController.requestReview()
#endif
            saveReviewPrompted()
        case .none:
            break
        }
    }

    private func saveReviewPrompted() {
        GlobalUserDefaults.reviewLastPromptedDate.wrappedValue = now()
        let successfulConnectionCount = GlobalUserDefaults.reviewSuccessfulConnectionCount.wrappedValue
        analytics.logEvent(Self.reviewPromptRequestedEvent, values: ["connections": successfulConnectionCount])
    }
}
