import Foundation
import Adapty

/// The store data of a product that the per-product paywall tags show.
public struct PaywallTagProduct {
    public let price: Decimal
    public let localizedPrice: String
    public let isYearly: Bool
    /// The length of the free trial the user can still take; nil when there is none.
    public let trialDuration: String?

    public init(price: Decimal, localizedPrice: String, isYearly: Bool, trialDuration: String?) {
        self.price = price
        self.localizedPrice = localizedPrice
        self.isYearly = isYearly
        self.trialDuration = trialDuration
    }
}

/// The strings that replace the custom tags of the Adapty paywall layouts.
/// Tags and string keys come from duality-config (`DualityConfig.Paywall`).
public enum PaywallTags {
    private static let featureDevicesKey = "Paywall.Feature.3"
    private static let saveKey = "Paywall.Plan.Save"
    private static let trialLineKey = "Paywall.Trial.Line"
    private static let perYearKey = "Paywall.Plan.PerYear"
    private static let perMonthKey = "Paywall.Plan.PerMonth"

    public static func replacements(
        for placement: DualityConfig.Paywall.Placement,
        products: [DualityConfig.Product: PaywallTagProduct],
        bundle: Bundle = .main
    ) -> [String: String] {
        var replacements: [String: String] = [:]
        for (tag, key) in placement.tags {
            replacements[tag] = replacement(
                tag: tag,
                key: key,
                placement: placement,
                products: products,
                bundle: bundle
            )
        }
        return replacements
    }

    public static func tagProducts(from products: [AdaptyPaywallProduct]) -> [DualityConfig.Product: PaywallTagProduct] {
        var tagProducts: [DualityConfig.Product: PaywallTagProduct] = [:]
        for product in products {
            guard let configProduct = DualityConfig.Product(rawValue: product.vendorProductId),
                  let localizedPrice = product.localizedPrice else {
                continue
            }
            tagProducts[configProduct] = PaywallTagProduct(
                price: product.price,
                localizedPrice: localizedPrice,
                isYearly: product.subscriptionPeriod?.unit == .year,
                trialDuration: freeTrialDuration(of: product)
            )
        }
        return tagProducts
    }

    private static func freeTrialDuration(of product: AdaptyPaywallProduct) -> String? {
        guard let offer = product.subscriptionOffer,
              offer.offerType == .introductory,
              offer.paymentMode == .freeTrial else {
            return nil
        }
        return offer.localizedSubscriptionPeriod
    }

    private static func replacement(
        tag: String,
        key: String,
        placement: DualityConfig.Paywall.Placement,
        products: [DualityConfig.Product: PaywallTagProduct],
        bundle: Bundle
    ) -> String {
        let product = DualityConfig.Paywall.tagProducts[tag].flatMap { products[$0] }
        switch key {
        case featureDevicesKey:
            return format(key, bundle: bundle, String(DualityConfig.Plans.Premium.maxDevices))
        case saveKey:
            return saving(of: product, placement: placement, products: products, bundle: bundle)
        case trialLineKey:
            return trialLine(of: product, bundle: bundle)
        default:
            return localized(key, bundle: bundle)
        }
    }

    private static func trialLine(of product: PaywallTagProduct?, bundle: Bundle) -> String {
        guard let product, let duration = product.trialDuration else {
            return ""
        }
        let period = localized(product.isYearly ? perYearKey : perMonthKey, bundle: bundle)
        return format(trialLineKey, bundle: bundle, duration, product.localizedPrice, period)
    }

    private static func saving(
        of yearly: PaywallTagProduct?,
        placement: DualityConfig.Paywall.Placement,
        products: [DualityConfig.Product: PaywallTagProduct],
        bundle: Bundle
    ) -> String {
        let monthly = placement.products.compactMap { products[$0] }.first { !$0.isYearly }
        guard let yearly, let monthly, monthly.price > 0 else {
            return ""
        }
        let saving = 1 - yearly.price / (monthly.price * 12)
        guard saving > 0 else {
            return ""
        }
        return format(saveKey, bundle: bundle, percent(saving))
    }

    private static func percent(_ value: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .percent
        formatter.maximumFractionDigits = 0
        formatter.roundingMode = .down
        return formatter.string(from: NSDecimalNumber(decimal: value)) ?? ""
    }

    private static func localized(_ key: String, bundle: Bundle) -> String {
        bundle.localizedString(forKey: key, value: nil, table: "Localizable")
    }

    private static func format(_ key: String, bundle: Bundle, _ arguments: CVarArg...) -> String {
        String(format: localized(key, bundle: bundle), locale: Locale.current, arguments: arguments)
    }
}
