@testable import Duality_VPN
import Foundation
import Quick
import Nimble

class ReviewPromptPolicySpec: QuickSpec {
    override class func spec() {
        describe("Review prompt policy") {
            let now = Date(timeIntervalSince1970: 1_700_000_000)
            let day: TimeInterval = 24 * 60 * 60

            func shouldPrompt(
                successfulConnectionCount: Int = 3,
                firstSuccessfulConnectionDate: Date? = now.addingTimeInterval(-2 * day),
                lastPromptedDate: Date? = nil,
                hadErrorThisSession: Bool = false
            ) -> Bool {
                ReviewPromptPolicy.shouldPrompt(
                    successfulConnectionCount: successfulConnectionCount,
                    firstSuccessfulConnectionDate: firstSuccessfulConnectionDate,
                    lastPromptedDate: lastPromptedDate,
                    now: now,
                    hadErrorThisSession: hadErrorThisSession
                )
            }

            context("user was never prompted") {
                it("does not prompt before the 3rd successful connection") {
                    expect(shouldPrompt(successfulConnectionCount: 0)).to(beFalse())
                    expect(shouldPrompt(successfulConnectionCount: 2)).to(beFalse())
                }

                it("prompts on the 3rd successful connection") {
                    expect(shouldPrompt(successfulConnectionCount: 3)).to(beTrue())
                }

                it("prompts on later successful connections") {
                    expect(shouldPrompt(successfulConnectionCount: 10)).to(beTrue())
                }

                it("does not prompt within 2 days of the first successful connection") {
                    expect(shouldPrompt(firstSuccessfulConnectionDate: now)).to(beFalse())
                    expect(shouldPrompt(
                        firstSuccessfulConnectionDate: now.addingTimeInterval(-2 * day + 1)
                    )).to(beFalse())
                }

                it("prompts 2 days after the first successful connection") {
                    expect(shouldPrompt(firstSuccessfulConnectionDate: now.addingTimeInterval(-2 * day))).to(beTrue())
                }

                it("does not prompt when an error occurred this session") {
                    expect(shouldPrompt(hadErrorThisSession: true)).to(beFalse())
                }
                
                it("does not prompt without the date of the first successful connection") {
                    expect(shouldPrompt(firstSuccessfulConnectionDate: nil)).to(beFalse())
                }
            }

            context("user was already prompted") {
                it("does not prompt again within 90 days") {
                    expect(shouldPrompt(lastPromptedDate: now)).to(beFalse())
                    expect(shouldPrompt(lastPromptedDate: now.addingTimeInterval(-89 * day))).to(beFalse())
                }

                it("prompts again after 90 days") {
                    expect(shouldPrompt(lastPromptedDate: now.addingTimeInterval(-90 * day))).to(beTrue())
                }

                it("does not prompt after 90 days before the 3rd successful connection") {
                    expect(shouldPrompt(
                        successfulConnectionCount: 2,
                        lastPromptedDate: now.addingTimeInterval(-200 * day)
                    )).to(beFalse())
                }

                it("does not prompt after 90 days when an error occurred this session") {
                    expect(shouldPrompt(
                        lastPromptedDate: now.addingTimeInterval(-200 * day),
                        hadErrorThisSession: true
                    )).to(beFalse())
                }
                
                it("does not prompt when the last prompt date is in the future") {
                    expect(shouldPrompt(lastPromptedDate: now.addingTimeInterval(day))).to(beFalse())
                }
            }
        }
    }
}
