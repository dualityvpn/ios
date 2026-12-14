@testable import Duality_VPN
import Foundation
import Quick
import Nimble

class MyAccountSubscriptionTypeSpec: QuickSpec {
    override class func spec() {
        describe("My account subscription type") {
            func profile(isPremium: Bool, accessLevel: UserProfile.Subscription.AccessLevel?) -> UserProfile {
                UserProfile(
                    userID: "user-1",
                    type: .customer,
                    email: "user@example.com",
                    isVerified: true,
                    subscription: .init(isPremium: isPremium, isLifetime: false, accessLevel: accessLevel, activeUntil: nil)
                )
            }

            func limits(maxUsage: Int?, nextReset: Date?) -> NetworkLimits {
                NetworkLimits(
                    limits: Limits(currentUsage: 0, maxUsage: maxUsage, nextReset: nextReset),
                    isOnline: nil,
                    isSuspended: nil
                )
            }

            context("a data pack bought before packs left sale") {
                let type = MyAccountViewModel.SubscriptionType.from(
                    profile: profile(isPremium: true, accessLevel: nil),
                    networkLimits: limits(maxUsage: 15_000_000_000, nextReset: nil)
                )

                it("still shows as a package") {
                    expect(type).to(equal(.package))
                    expect(type?.typeDescription).to(equal(Loc.Account.Subscription.Description.package))
                }

                it("offers premium instead of another package") {
                    expect(type?.buttonTitle).to(equal(Loc.Account.Subscription.Button.premium))
                }
            }

            it("offers premium to a free user") {
                let type = MyAccountViewModel.SubscriptionType.from(
                    profile: profile(isPremium: false, accessLevel: nil),
                    networkLimits: limits(maxUsage: 1_000_000_000, nextReset: Date())
                )

                expect(type).to(equal(.free))
                expect(type?.buttonTitle).to(equal(Loc.Account.Subscription.Button.premium))
            }
        }
    }
}
