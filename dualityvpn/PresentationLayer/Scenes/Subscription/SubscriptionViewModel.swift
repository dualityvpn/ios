import Combine
import Foundation
import SubscriptionService

@MainActor
final class SubscriptionViewModel: ObservableObject {
    @Published var isShowSuccessRestorePurchases: Bool = false
    @Published private(set) var selectedPackage: DualityConfig.Product?
    @Published private(set) var isLoadingProducts: Bool = true
    var subscriptionService: SubscriptionService
    
    let profileRepository: ProfileRepositoryProtocol
    private var cancellables = [AnyCancellable]()
    private static let productsLoadAttempts = 3
    
    init(subscriptionService: SubscriptionService, profileRepository: ProfileRepositoryProtocol) {
        self.subscriptionService = subscriptionService
        self.profileRepository = profileRepository
        loadProducts()
    }
    
    /// Loads paywall products, retrying with backoff. When it finishes without the prices,
    /// the view offers a retry instead of loading forever.
    func loadProducts() {
        isLoadingProducts = true
        Task {
            for attempt in 1...Self.productsLoadAttempts {
                do {
                    try await subscriptionService.updatingPaywallProducts()
                    break
                } catch {
                    if attempt < Self.productsLoadAttempts {
                        try? await Task.sleep(nanoseconds: UInt64(attempt) * 1_000_000_000)
                    }
                }
            }
            isLoadingProducts = false
        }
    }
    
    func buySubscription( successfulAction: @escaping () -> ()) {
        ServicesDI.shared.dualityAppViewModel.isPaymentWindowOpen.toggle()
        
        Task {
            do {
                if let selectedPackage {
                    _ = try await subscriptionService.purchaseProduct(type: selectedPackage)
                    successfulAction()
                }
                
                print("SUBSCRIPTION DID SUCCESS")
            } catch {
                PresentationDI.shared.toastHandler.showAlert(error: error)
            }
        }
    }
    
    func productPrice(for type: DualityConfig.Product) -> ProductPrice? {
        subscriptionService.getProductPrice(for: type)
    }

    func renewalTerms() -> String? {
        guard let selectedPackage, let price = productPrice(for: selectedPackage) else {
            return nil
        }
        switch selectedPackage {
        case .basicMonthly, .premiumMonthly:
            return Loc.Subscriptions.renewalTerms(price.formatted, Loc.Subscriptions.Monthly.label)
        case .basicYearly, .premiumYearly:
            return Loc.Subscriptions.renewalTerms(price.formatted, Loc.Subscriptions.Yearly.label)
        default:
            return nil
        }
    }

    func restorePurchasesTapped() {
        Task {
            do {
                try await subscriptionService.restorePurchase()
                isShowSuccessRestorePurchases = true
            } catch {
                PresentationDI.shared.toastHandler.showAlert(error: error)
            }
        }
    }
    
    func isSelectedButton(package: DualityConfig.Product) -> Bool {
        selectedPackage == package
    }
    
    func setPackage(package: DualityConfig.Product) {
        selectedPackage = package
    }
    
    func clearSelectedPackage() {
        selectedPackage = nil
    }
    
}
