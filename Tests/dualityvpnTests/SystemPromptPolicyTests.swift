@testable import Duality_VPN
import Quick
import Nimble

class SystemPromptPolicySpec: QuickSpec {
    override class func spec() {
        describe("Prompt after a successful connection") {
            func prompt(
                isNotificationPermissionUndetermined: Bool,
                askedForNotificationsThisSession: Bool = false,
                shouldPromptReview: Bool
            ) -> PostConnectionPrompt {
                SystemPromptPolicy.promptAfterConnection(
                    isNotificationPermissionUndetermined: isNotificationPermissionUndetermined,
                    askedForNotificationsThisSession: askedForNotificationsThisSession,
                    shouldPromptReview: shouldPromptReview
                )
            }
            
            context("notification permission was never asked") {
                it("asks for notifications") {
                    expect(prompt(isNotificationPermissionUndetermined: true, shouldPromptReview: false)).to(equal(.notifications))
                }
                
                it("asks for notifications instead of the review") {
                    expect(prompt(isNotificationPermissionUndetermined: true, shouldPromptReview: true)).to(equal(.notifications))
                }
                
                it("does not ask for notifications twice in a session") {
                    expect(prompt(
                        isNotificationPermissionUndetermined: true,
                        askedForNotificationsThisSession: true,
                        shouldPromptReview: false
                    )).to(equal(PostConnectionPrompt.none))
                }
            }
            
            context("user already answered the notification prompt") {
                it("asks for the review when it is due") {
                    expect(prompt(isNotificationPermissionUndetermined: false, shouldPromptReview: true)).to(equal(.review))
                }
                
                it("shows nothing when the review is not due") {
                    expect(prompt(isNotificationPermissionUndetermined: false, shouldPromptReview: false)).to(equal(PostConnectionPrompt.none))
                }
            }
        }
    }
}
