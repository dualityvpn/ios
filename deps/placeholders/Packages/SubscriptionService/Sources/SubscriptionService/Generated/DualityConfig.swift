// Generated from products.json, plans.json and paywalls.json
// DO NOT EDIT - This file is auto-generated

/// Products, plan parameters and paywalls of duality-config.
public enum DualityConfig {

    /// One case per product. The raw value is the App Store product id.
    public enum Product: String, CaseIterable {
        case bandwidthLarge = "example.data.large"
        case bandwidthMedium = "example.data.medium"
        case bandwidthSmall = "example.data.small"
        case basicMonthly = "example.basic.month"
        case basicYearly = "example.basic.year"
        case premiumMonthly = "example.premium.month"
        case premiumYearly = "example.premium.year"

        /// Data the product grants, in GB; nil when it is unlimited.
        public var gbLimit: Int? {
            switch self {
            case .bandwidthLarge: return 100
            case .bandwidthMedium: return 50
            case .bandwidthSmall: return 10
            case .basicMonthly: return nil
            case .basicYearly: return nil
            case .premiumMonthly: return nil
            case .premiumYearly: return nil
            }
        }

        /// The backend package the product grants.
        public var internalPackageId: String {
            switch self {
            case .bandwidthLarge: return "LARGE"
            case .bandwidthMedium: return "MEDIUM"
            case .bandwidthSmall: return "SMALL"
            case .basicMonthly: return "RECCURENT_BASIC"
            case .basicYearly: return "RECCURENT_BASIC"
            case .premiumMonthly: return "RECURRENT_MEDIUM"
            case .premiumYearly: return "RECURRENT_LARGE"
            }
        }

        /// The App Store free trial of a new subscriber (ISO 8601, e.g. P7D); nil when there is none.
        public var trial: String? {
            switch self {
            case .bandwidthLarge: return nil
            case .bandwidthMedium: return nil
            case .bandwidthSmall: return nil
            case .basicMonthly: return nil
            case .basicYearly: return nil
            case .premiumMonthly: return "P14D"
            case .premiumYearly: return "P14D"
            }
        }
    }

    public enum Plans {
        public enum Free {
            public static let welcomeGb = 2
            public static let recurringMb = 250
            public static let recurringTtlDays = 2
            public static let enforcementEnabled = true
            public static let servers = 2
            public static let maxDevices = 2
        }

        public enum Basic {
            public static let maxDevices = 3
        }

        public enum Premium {
            public static let maxDevices = 6
        }
    }

    public enum Referral {
        public static let rewardGb = 5
        public static let referrerRewardGb = 5
        public static let referredRewardGb = 5
        public static let codeExpiryDays = 14
        public static let maxActiveCodesPerUser = 4
        public static let deferredRewardExpiryDays = 21
    }

    /// Paywall placements and the custom tags of their Adapty layouts (config/paywalls.json).
    public enum Paywall {
        /// The tag of the paywall title; each placement maps it to its own string.
        public static let titleTag = "PW_TITLE"

        /// Every other tag of a layout -> the key of the app string it shows.
        public static let tags: [String: String] = [
            "PW_SUBTITLE": "Paywall.Subtitle",
            "PW_F1": "Paywall.Feature.1",
            "PW_F2": "Paywall.Feature.2",
            "PW_F3": "Paywall.Feature.3",
            "PW_F4": "Paywall.Feature.4",
            "PW_YEARLY": "Paywall.Plan.Yearly",
            "PW_MONTHLY": "Paywall.Plan.Monthly",
            "PW_PER_YEAR": "Paywall.Plan.PerYear",
            "PW_PER_MONTH": "Paywall.Plan.PerMonth",
            "PW_SAVE": "Paywall.Plan.Save",
            "PW_TRIAL_YEARLY": "Paywall.Trial.Line",
            "PW_TRIAL_MONTHLY": "Paywall.Trial.Line",
            "PW_CTA_TRIAL": "Paywall.CTA.Trial",
            "PW_CTA": "Paywall.CTA.Subscribe",
            "PW_RENEWAL": "Paywall.Renewal",
            "PW_RESTORE": "Paywall.Restore",
            "PW_TERMS": "Paywall.Terms",
            "PW_PRIVACY": "Paywall.Privacy",
        ]

        /// Tags whose string is filled from this product in the store (trial, price, saving).
        public static let tagProducts: [String: Product] = [
            "PW_SAVE": .premiumYearly,
            "PW_TRIAL_YEARLY": .premiumYearly,
            "PW_TRIAL_MONTHLY": .premiumMonthly,
        ]

        /// One case per Adapty placement. The raw value is the placement id.
        public enum Placement: String, CaseIterable {
            case onboarding = "example_onboarding"
            case trafficOut = "example_traffic_out"

            /// The key of the string the title tag shows.
            public var titleKey: String {
                switch self {
                case .onboarding: return "Paywall.Onboarding.Title"
                case .trafficOut: return "Paywall.TrafficOut.Title"
                }
            }

            /// The Adapty paywall assigned to the placement; nil until there is one.
            public var adaptyPaywallId: String? {
                switch self {
                case .onboarding: return "example_paywall"
                case .trafficOut: return nil
                }
            }

            /// The products of the paywall in display order.
            public var products: [Product] {
                switch self {
                case .onboarding: return [.premiumYearly, .premiumMonthly]
                case .trafficOut: return [.premiumYearly, .premiumMonthly]
                }
            }

            /// The product the paywall selects first.
            public var highlightedProduct: Product {
                switch self {
                case .onboarding: return .premiumYearly
                case .trafficOut: return .premiumYearly
                }
            }

            /// Every tag of the layout -> the key of the app string it shows, the title included.
            public var tags: [String: String] {
                Paywall.tags.merging([Paywall.titleTag: titleKey]) { _, title in title }
            }
        }
    }
}
