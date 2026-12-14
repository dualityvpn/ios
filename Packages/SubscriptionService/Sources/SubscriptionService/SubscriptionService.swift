import Adapty
import AdaptyUI
import Foundation
import Combine
import StoreKit
import Logger

public enum SubscriptionServiceError: Error {
    case networkError
    case serverError
    case invalidProduct
    case paymentFailed(reason: Error)
    case validationFailed
    case productFetchFailed
    case restorePurchasesFailed
}

public struct ProductPrice {
    public let amount: Decimal
    public let currencySymbol: String
    
    /// e.g. “9.99€”
    public var formatted: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 2
        let number = NSDecimalNumber(decimal: amount)
        let priceString = formatter.string(from: number) ?? "\(number)"
        return priceString + currencySymbol
    }
    
    public var formattedPerMounth: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 2
        let number = NSDecimalNumber(decimal: amount / 12)
        let priceString = formatter.string(from: number) ?? "\(number)"
        return priceString + currencySymbol
    }
}

public class SubscriptionService: ObservableObject {
    public struct Configuration {
        public init(
            placementsId: [String],
            publicAPIKey: String
        ) {
            self.placementsId = placementsId
            self.publicAPIKey = publicAPIKey
        }
        
        let placementsId: [String]
        let publicAPIKey: String
    }
    
    @Published public var subscriptionProfile: SubscriptionProfile?

    private var adaptyProducts: [AdaptyPaywallProduct] = []
    private let configuration: Result<Configuration, Error>

    /// In-flight products fetch shared by concurrent callers
    @MainActor private var productsTask: Task<[AdaptyPaywallProduct], Error>?
    private static let activationTimeout: TimeInterval = 10
    
    /// A failed configuration is reported by `activate` and by the loading of products.
    public init(
        configuration: Result<Configuration, Error>
    ) {
        self.configuration = configuration
        Adapty.delegate = self
    }
    
    /// initialize  Adapty SDK
    @MainActor
    public func activate(userID:String) async throws {
        let configuration = try configuration.get()

        if !(await Adapty.isActivated) {
            let configurationBuilder = AdaptyConfiguration
                .builder(withAPIKey: configuration.publicAPIKey)
                .with(customerUserId: userID)
                .with(idfaCollectionDisabled: true)
                .with(ipAddressCollectionDisabled: true)

            try await Adapty.activate(with: configurationBuilder.build())
            try await AdaptyUI.activate()
            _ = try await fetchPaywallProducts()
        }
    }

    #if DEBUG
    /// Debug builds: activates Adapty with an anonymous profile, so a paywall can be shown before login
    @MainActor
    public func activateWithoutUser() async throws {
        let configuration = try configuration.get()

        if !(await Adapty.isActivated) {
            let configurationBuilder = AdaptyConfiguration
                .builder(withAPIKey: configuration.publicAPIKey)
                .with(idfaCollectionDisabled: true)
                .with(ipAddressCollectionDisabled: true)

            try await Adapty.activate(with: configurationBuilder.build())
            try await AdaptyUI.activate()
        }
    }
    #endif
    
    /// buy subscription
    public func purchaseProduct(type: DualityConfig.Product) async throws {
        do {
            let products = try await fetchPaywallProducts()
            guard let product = products.first(where: { $0.vendorProductId == type.rawValue }) else {
                nonFatalError(message: "fetching purchase product")
                throw SubscriptionServiceError.invalidProduct
            }
            if let profile = try await Adapty.makePurchase(product: product).profile {
                subscriptionProfile = subscriptionAdapter(profile)
            }
        } catch {
            throw SubscriptionServiceError.paymentFailed(reason: error)
        }
    }
    
    /// Restore Purchase
    public func restorePurchase() async throws {
        do {
            try await AppStore.sync()
        } catch {
            throw SubscriptionServiceError.restorePurchasesFailed
        }
        
        let _ = try? await Adapty.restorePurchases()
    }
    /// Loads the latest Adapty profile: an access level granted outside the store (a voucher key)
    /// shows there before the SDK's own refresh
    @MainActor
    public func refreshProfile() async throws {
        let profile = try await Adapty.getProfile()
        subscriptionAdapter(profile).map {
            subscriptionProfile = $0
        }
    }

    /// Auth user
    public func initializeUser(userID: String) async {
        do {
            try await Adapty.identify(userID)
        } catch {
            nonFatalError(message: "Error identifying user", info: ["error": error.localizedDescription])
        }
    }
    
    public func logout() {
        Adapty.logout()

        subscriptionProfile = nil
    }

    // MARK: - AppsFlyer Attribution Integration

    /// Adapty reports purchases to AppsFlyer by this id, so it is set without waiting for the attribution data
    public func setAppsFlyerId(_ appsFlyerId: String) async throws {
        try await Adapty.setIntegrationIdentifier(key: "appsflyer_id", value: appsFlyerId)
    }

    /// Update attribution data from AppsFlyer
    /// - Parameters:
    ///   - attribution: Attribution data from AppsFlyer
    ///   - appsFlyerId: AppsFlyer UID (optional, but recommended for AppsFlyer)
    public func updateAppsFlyerAttribution(_ attribution: [AnyHashable: Any], appsFlyerId: String?) async throws {
        if let appsFlyerId, !appsFlyerId.isEmpty {
            try await Adapty.setIntegrationIdentifier(key: "appsflyer_id", value: appsFlyerId)
        }
        let sendableAttribution: [String: any Sendable] = attribution.reduce(into: [:]) { result, item in
            if let stringKey = item.key as? String {
                result[stringKey] = item.value
            }
        }
        try await Adapty.updateAttribution(sendableAttribution, source: "appsflyer")
    }

    public func updatingPaywallProducts() async throws {
        adaptyProducts = try await fetchPaywallProducts()
    }
    
    public func getProductPrice(for type: DualityConfig.Product) -> ProductPrice? {
        guard
            let product = adaptyProducts.first(where: { $0.vendorProductId == type.rawValue }),
            let symbol = getCurrencySymbol(product.currencyCode)
        else {
            return nil
        }
        return ProductPrice(amount: product.price, currencySymbol: symbol)
    }

    
    /// - Fetch paywall products
    @MainActor
    private func fetchPaywallProducts() async throws -> [AdaptyPaywallProduct] {
        if let productsTask {
            return try await productsTask.value
        }
        
        let task = Task { try await loadPaywallProducts() }
        productsTask = task
        defer { productsTask = nil }
        return try await task.value
    }
    
    /// A failing placement is skipped; throws only if no products were loaded at all
    private func loadPaywallProducts() async throws -> [AdaptyPaywallProduct] {
        let configuration = try configuration.get()

        try await waitForActivation()
        
        var products: [AdaptyPaywallProduct] = []
        for placementId in configuration.placementsId {
            do {
                let paywall = try await Adapty.getPaywall(placementId: placementId)
                products += try await Adapty.getPaywallProducts(paywall: paywall)
            } catch {
                nonFatalError(
                    message: "fetching paywall products",
                    info: ["placement": placementId, "error": error.localizedDescription]
                )
            }
        }
        
        guard !products.isEmpty else {
            throw SubscriptionServiceError.productFetchFailed
        }
        return products
    }
    
    /// Adapty is activated only once the user profile arrives, so paywall requests issued
    /// earlier (e.g. at startup) would fail with `AdaptyError.notActivated`
    private func waitForActivation() async throws {
        let deadline = Date().addingTimeInterval(Self.activationTimeout)
        while !(await Adapty.isActivated) {
            guard Date() < deadline else {
                throw SubscriptionServiceError.productFetchFailed
            }
            try await Task.sleep(nanoseconds: 100_000_000)
        }
    }
    
    private func subscriptionAdapter(_ profile: AdaptyProfile) -> SubscriptionProfile? {
        if profile.profileId == "" || profile.profileId.isEmpty {
            nonFatalError(message: "profile.profileId is empty")
        }
        
        if let firstAccessLevel = profile.accessLevels.first?.value {
            let subscriptionProfile = SubscriptionProfile(
                id: profile.profileId,
                isActive: firstAccessLevel.isActive,
                activatedDate: firstAccessLevel.activatedAt,
                expiresAt: firstAccessLevel.expiresAt,
                isLifeTime: firstAccessLevel.isLifetime,
                willRenew: firstAccessLevel.willRenew
            )
            
            return subscriptionProfile
        }
        
        return SubscriptionProfile(
            id: profile.profileId,
            isActive: false,
            activatedDate: nil, 
            expiresAt: nil,
            isLifeTime: false,
            willRenew: false
        )
    }
    
    private func convertDecimalToString(_ value: Decimal) -> String? {
        let formatter = NumberFormatter()
        formatter.maximumFractionDigits = 1
        formatter.minimumFractionDigits = 1
        formatter.numberStyle = .decimal
        
        if let formattedString = formatter.string(from: value as NSNumber) {
            return formattedString
        }
        return nil
    }
    
    private func getCurrencySymbol(_ currencyCode: String?) -> String? {
        let symbols: [String: String]? = {
            if let url = Bundle.main.url(forResource: "currency_symbols", withExtension: "json") {
                do {
                    let data = try Data(contentsOf: url)
                    let symbols = try JSONDecoder().decode([String: String].self, from: data)
                    return symbols
                } catch {
                    nonFatalError(message: "non reading currency JSON")
                    return nil
                }
            } else {
                nonFatalError(message: "currency_symbols.json file not found")
                return nil
            }
        }()
        
        guard let code = currencyCode, !code.isEmpty else {
            nonFatalError(message: "Currency code not found")
            return nil
        }
        
        return symbols?[code]
    }
    
    private func nonFatalError(message: String, info: [String:String] = [:]) {
        AssertionLogger.shared.log(message, level: .info, domain: "subscription service", info: info)
    }
    
}

extension SubscriptionService: AdaptyDelegate {
    public nonisolated func shouldAddStorePayment(for product: AdaptyDeferredProduct) -> Bool {
        print(product)
        return true
    }

    public func didLoadLatestProfile(_ profile: AdaptyProfile) {
        subscriptionAdapter(profile).map {
            subscriptionProfile = $0
        }
    }
}

public struct SubscriptionProfile: Equatable {
    public let id: String
    public let isActive: Bool
    public let activatedDate: Date?
    public let expiresAt: Date?
    public let isLifeTime: Bool
    public let willRenew: Bool
}
