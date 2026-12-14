@testable import Duality_VPN
import Foundation
import Quick
import Nimble
import SubscriptionService

class PaywallTagsSpec: QuickSpec {
    override class func spec() {
        describe("Paywall tags") {
            let yearly = PaywallTagProduct(
                price: 79.99,
                localizedPrice: "$79.99",
                isYearly: true,
                trialDuration: "7 days"
            )
            let monthly = PaywallTagProduct(
                price: 9.99,
                localizedPrice: "$9.99",
                isYearly: false,
                trialDuration: nil
            )
            let products: [DualityConfig.Product: PaywallTagProduct] = [
                .premiumYearly: yearly,
                .premiumMonthly: monthly
            ]
            let english = localeBundle("en")

            func replacements(
                _ placement: DualityConfig.Paywall.Placement = .onboarding,
                products: [DualityConfig.Product: PaywallTagProduct] = products,
                bundle: Bundle = english
            ) -> [String: String] {
                PaywallTags.replacements(for: placement, products: products, bundle: bundle)
            }

            it("ships every app locale") {
                expect(appLocales.count).to(beGreaterThanOrEqualTo(21))
            }

            it("resolves every tag of every placement for every app locale") {
                let fullProducts = [
                    DualityConfig.Product.premiumYearly: yearly,
                    .premiumMonthly: PaywallTagProduct(
                        price: 9.99,
                        localizedPrice: "$9.99",
                        isYearly: false,
                        trialDuration: "7 days"
                    )
                ]
                for locale in appLocales {
                    let bundle = localeBundle(locale)
                    for placement in DualityConfig.Paywall.Placement.allCases {
                        let resolved = replacements(placement, products: fullProducts, bundle: bundle)
                        for (tag, key) in placement.tags {
                            let text = resolved[tag] ?? ""
                            expect(text).toNot(beEmpty(), description: "\(locale) \(placement) \(tag)")
                            expect(text).toNot(equal(key), description: "\(locale) \(placement) \(tag)")
                            expect(text).toNot(contain("$@"), description: "\(locale) \(placement) \(tag)")
                        }
                    }
                }
            }

            it("leaves only per-product tags empty when a product has no offer") {
                for (tag, text) in replacements() where text.isEmpty {
                    expect(DualityConfig.Paywall.tagProducts[tag]).toNot(beNil(), description: tag)
                }
                expect(replacements()["PW_TRIAL_MONTHLY"]).to(equal(""))
            }

            it("uses the placement's own title") {
                expect(replacements(.onboarding)[DualityConfig.Paywall.titleTag])
                    .to(equal(english.localizedString(forKey: "Paywall.Onboarding.Title", value: nil, table: nil)))
                expect(replacements(.trafficOut)[DualityConfig.Paywall.titleTag])
                    .to(equal(english.localizedString(forKey: "Paywall.TrafficOut.Title", value: nil, table: nil)))
            }

            it("fills the device count from the plans") {
                expect(replacements()["PW_F3"]).to(contain(String(DualityConfig.Plans.Premium.maxDevices)))
            }

            it("fills the trial line from the store product") {
                expect(replacements()["PW_TRIAL_YEARLY"]).to(equal("7 days free, then $79.99 per year"))
            }

            it("computes the saving of the yearly plan against twelve monthly payments") {
                expect(replacements()["PW_SAVE"]).to(contain("33"))
            }

            it("handles a missing product") {
                let resolved = replacements(products: [.premiumYearly: yearly])
                expect(resolved["PW_SAVE"]).to(equal(""))
                expect(resolved["PW_TRIAL_MONTHLY"]).to(equal(""))
                expect(resolved["PW_TRIAL_YEARLY"]).toNot(beEmpty())
            }

            it("handles no products at all") {
                let resolved = replacements(products: [:])
                expect(resolved.count).to(equal(DualityConfig.Paywall.Placement.onboarding.tags.count))
                expect(resolved["PW_SAVE"]).to(equal(""))
                expect(resolved["PW_TRIAL_YEARLY"]).to(equal(""))
                expect(resolved["PW_CTA"]).toNot(beEmpty())
            }
        }
    }

    private static var appLocales: [String] {
        Bundle.main.localizations.filter { $0 != "Base" }
    }

    private static func localeBundle(_ locale: String) -> Bundle {
        let path = Bundle.main.path(forResource: locale, ofType: "lproj") ?? ""
        return Bundle(path: path) ?? .main
    }
}
