import Foundation
import SwiftUI
import Alamofire
import SubscriptionService
import NetworkLayer
import Pulse

final class ServicesDI {
    
    static let shared = ServicesDI()

    // MARK: - Environment file
    // Read once. A part that could not be read holds the error, which its consumer reports
    // when it needs the part.
    let backendEndpoints: Result<BackendEndpoints, Error>
    let configDecryptionSecrets: Result<ConfigDecryptionSecrets, Error>
    let adaptyConfig: Result<AdaptyConfig, Error>
    let appsFlyerConfig: Result<AppsFlyerConfig, Error>
    let firebaseConfig: Result<FirebaseConfig, Error>
    let appStoreLink: Result<AppStoreLink, Error>
    let routerSetupGuide: Result<RouterSetupGuide, Error>
    let legalLinks: LegalLinks

    private init() {
        let file = Result { try EnvironmentFile(bundle: .main) }

        backendEndpoints = file.flatMap { file in Result { try BackendEndpoints(file: file) } }
        configDecryptionSecrets = file.flatMap { file in Result { try ConfigDecryptionSecrets(file: file) } }
        adaptyConfig = file.flatMap { file in Result { try AdaptyConfig(file: file) } }
        appsFlyerConfig = file.flatMap { file in Result { try AppsFlyerConfig(file: file) } }
        firebaseConfig = file.flatMap { file in Result { try FirebaseConfig(file: file) } }
        appStoreLink = file.flatMap { file in Result { try AppStoreLink(file: file) } }
        routerSetupGuide = file.flatMap { file in Result { try RouterSetupGuide(file: file) } }
        legalLinks = (try? LegalLinks(file: file.get())) ?? .publicWebsite
    }
    
    // MARK: - Network base
    lazy var storage = DualityAppStorage()
    lazy var dualityAppViewModel = DualityAppViewModel()

    lazy var endpointFallbackInterceptor = EndpointFallbackInterceptor()
    lazy var nonAuthNetworkManager = NetworkManager(interceptor: endpointFallbackInterceptor)
    lazy var plainNetworkManager = NetworkManager(interceptor: nil)
    lazy var pingNetworkManager = NetworkManager(
        interceptor: nil,
        requestTimeInterval: 4,
        eventMonitor: NetworkLoggerEventMonitor(type: .ping))
    lazy var networkManager = NetworkManager(
        interceptor: Interceptor(
            adapters: [endpointFallbackInterceptor, authenticationinterceptor],
            retriers: [endpointFallbackInterceptor, authenticationinterceptor]
        )
    )
    lazy var authenticationinterceptor = AuthenticationInterceptor(
        authenticator: JWTAuthenticator(),
        credential: keychainWrapper.jwtModel
    )
    
    lazy var subscriptionService = SubscriptionService(
        configuration: adaptyConfig.map {
            SubscriptionService.Configuration(placementsId: $0.placementsIds, publicAPIKey: $0.publicAPIKey)
        }
    )
    @MainActor lazy var paywallPresentationService = PaywallPresentationService()
    lazy var connectivityStateService = ConnectivityStateService()
    lazy var profileService = ProfileService(networkManager: networkManager)
    lazy var authorisationRepository = AuthorizationRepository(
        authorizationService: authorizationService,
        profileService: profileService,
        keychain: keychainWrapper,
        biometricService: biometricService,
        authenticationinterceptor: authenticationinterceptor,
        appStorage: storage,
        subscriptionService: subscriptionService,
        firstLaunchConfigurator: firstLaunchConfigurator
    )
    lazy var routingService = RoutingService(networkManager: networkManager)
    lazy var routingRepository = RoutingRepository(routingService: routingService, countryService: countryService)
    
    lazy var countryService = CountryService()
    
    lazy var authorizationService = AuthorizationService(networkManager: nonAuthNetworkManager)
    #if os(macOS)
    lazy var socialAuthService = SocialAuthService(dualityAppViewModel: dualityAppViewModel)
    #else
    lazy var socialAuthService = SocialAuthService()
    #endif
    
    lazy var vpnConfigurationSerivce = VPNConfigurationService(networkManager: networkManager)
    lazy var vpnConfigurationVersionPolicy: VPNConfigurationVersionPolicyProtocol = VPNConfigurationVersionPolicy()
    lazy var vpnConnectionRepository: VPNConnectionRepositoryProtocol = VPNConnectionRepository(
        configurationService: vpnConfigurationSerivce,
        interactor: VPNInteractor.shared,
        versionPolicy: vpnConfigurationVersionPolicy
    )
    
    lazy var profileRepository = ProfileRepository(profileService: profileService, subscriptionService: subscriptionService)
    
    lazy var clientService = ClientService(networkManage: networkManager)
    lazy var clientRepository = ClientRepository(clientService: clientService)
    
    lazy var serverService = ServerService(networkManager: networkManager)
    lazy var serverRepository = ServerRepository(serverService: serverService)
    
    lazy var biometricService = BiometricService(keychain: keychainWrapper, dualityAppViewModel: dualityAppViewModel)
    
    lazy var keychainWrapper = KeychainWrapper()
    
    lazy var notificationService: NotificationServiceProtocol = NotificationService()
    
    lazy var shareManager: ShareManagerProtocol = ShareManager()
    
    lazy var decryptor = Decryptor()
    lazy var connectivityHostsService = ConnectivityHostsService(
        networkManager: plainNetworkManager,
        decryptor: decryptor,
        secrets: configDecryptionSecrets
    )

    lazy var referralService = ReferralService(networkManager: networkManager, appsFlyerConfig: appsFlyerConfig)
    lazy var codeService = CodeService(networkManager: networkManager)
    lazy var codeRepository = CodeRepository(
        codeService: codeService,
        profileRepository: profileRepository,
        subscriptionRefresher: subscriptionService
    )
    
    lazy var reviewPromptService: ReviewPromptServiceProtocol = ReviewPromptService(analytics: appsFlyerConfigurator)

    lazy var languageManager = LanguageManager.shared

    lazy var clientInfoService = ClientInfoService()

    // MARK: - Configurators
    lazy var firstLaunchConfigurator = FirstLaunchConfigurator(keychainWrapper: keychainWrapper)
    lazy var pulseConfigurator = PulseConfigurator()
    lazy var subscriptionsConfigurator = SubscriptionsConfigurator(subscriptionService: subscriptionService, profileRepository: profileRepository)
    lazy var firebaseConfigurator = FirebaseConfigurator(config: firebaseConfig)
    lazy var assertationConfigurator = AssertationConfigurator()
    lazy var navigationBarConfigurator = NavigationBarConfigurator()
    lazy var connectivityHostConfigurator = ConnectivityHostConfigurator(service: connectivityHostsService)
    lazy var versionCheckerConfigurator = VersionCheckerConfigurator(clientRepository: clientRepository)
    lazy var appsFlyerConfigurator = AppsFlyerConfigurator(config: appsFlyerConfig)
    
    lazy var innerNotificationHandler = InnerNotificationHandler()
    
}

final class PresentationDI {
    static let shared = PresentationDI()
    
    lazy var toastHandler = ToastAlertManager()
    
    private init() {
        _ = toastHandler // Ini
    }
    private lazy var serviceDI = ServicesDI.shared
    
    @MainActor
    func applicationCoordinatorView() -> ApplicationCoordinatorView {
        ApplicationCoordinatorView(viewModel: coordinatorViewModel())
    }
    
    @MainActor
    func myAccountView() -> MyAccountView {
        MyAccountView(
            viewModel: .init(
                profileRepository: self.serviceDI.profileRepository,
                authorisationRepository: self.serviceDI.authorisationRepository,
                subscriptionService: self.serviceDI.subscriptionService
            )
        )
    }
    
    @MainActor
    func changeEmail() -> ChangeEmailView {
        ChangeEmailView(viewModel: .init(profileService: serviceDI.profileService))
    }
    
    @MainActor
    func changePassword() -> ChangePasswordView {
        ChangePasswordView(viewModel: .init(profileService: serviceDI.profileService, biometricService: serviceDI.biometricService))
    }
    
    @MainActor
    func languageSelectionView() -> LanguageSelectionView {
        LanguageSelectionView()
    }
    
    @MainActor
    func networkPrivacyView() -> NetworkPrivacyView {
        NetworkPrivacyView(
            viewModel: .init(
                clientService: serviceDI.clientService,
                routingRepository: serviceDI.routingRepository,
                countryService: serviceDI.countryService
            )
        )
    }
    
    @MainActor
    func subscriptionsView() -> SubscriptionsView {
        let viewModel = SubscriptionViewModel(subscriptionService: serviceDI.subscriptionService, profileRepository: serviceDI.profileRepository)
        
        return SubscriptionsView(viewModel: viewModel)
    }
    
    @MainActor
    func notificationView() -> NotificationView {
        NotificationView(viewModel: NotificationViewModel())
    }
    
    @MainActor
    func userSettings() -> UserSettingsView {
        UserSettingsView(viewModel: .init())
    }

    @MainActor
    func policyFlowView() -> PolicyFlowView {
        PolicyFlowView(
            viewModel: PolicyFlowViewModel(
                profileService: serviceDI.profileService,
                onCompletion: {
                    Task { @MainActor in
                        // Reset the policy flow presentation state
                        NotificationCenter.default.post(name: .hidePolicyAcceptance, object: nil)
                    }
                }
            )
        )
    }
    
    @MainActor
    func routingRuleSettingsView() -> RoutingRuleSettingsView {
        RoutingRuleSettingsView(
            viewModel: .init(
                userRoutingModel: nil,
                routingRepository: serviceDI.routingRepository,
                serverRepository: serviceDI.serverRepository,
                countryService: serviceDI.countryService
            )
        )
    }
    
    @MainActor
    func routingListView() -> RoutingListView {
        return RoutingListView(
            viewModel: RoutingListViewModel(routingRepository: serviceDI.routingRepository)
        )
    }
    
    @MainActor
    func routingOnboardView() -> RoutingOnboardView {
        RoutingOnboardView()
    }
    
    @MainActor
    func dashboardViewModel() -> DashboardViewModel {
        DashboardViewModel(
            vpnConnectionRepository: serviceDI.vpnConnectionRepository,
            clientService: serviceDI.clientService,
            authorizationRepository: serviceDI.authorisationRepository,
            connectivityStateService: serviceDI.connectivityStateService,
            profileRepository: serviceDI.profileRepository,
            serverRepository: serviceDI.serverRepository,
            routingRepository: serviceDI.routingRepository,
            shareManager: serviceDI.shareManager,
            connectivityHostsService: serviceDI.connectivityHostsService,
            clientRepository: serviceDI.clientRepository,
            subscriptionService: serviceDI.subscriptionService,
            paywallPresentationService: serviceDI.paywallPresentationService,
            reviewPromptService: serviceDI.reviewPromptService
        )
    }
    
    @MainActor func coordinatorViewModel() -> ApplicationCoordinatorViewModel {
        ApplicationCoordinatorViewModel(
            authorizationRepository: serviceDI.authorisationRepository,
            profileRepository: serviceDI.profileRepository,
            clientRepository: serviceDI.clientRepository,
            appStoreLink: serviceDI.appStoreLink
        )
    }
    
    @MainActor
    func recoverAccout(isShowing: Binding<Bool>) -> RecoverAccountView {
        RecoverAccountView(viewModel: .init(authorizationRepository: serviceDI.authorisationRepository), isShowing: isShowing)
    }
    
    @MainActor
    func signIn() -> SignInView {
        SignInView(
            viewModel: .init(
                authorizationRepository: serviceDI.authorisationRepository,
                biometricService: serviceDI.biometricService,
                socialAuthService: serviceDI.socialAuthService
            )
        )
    }
    
    @MainActor
    func signUp() -> SignUpView {
        SignUpView(viewModel: SignUpViewModel(
            authorizationRepository: serviceDI.authorisationRepository,
            socialAuthService: serviceDI.socialAuthService
        ))
    }
    
    @MainActor
    func registrationView(isShowing: Binding<Bool>) -> RegistrationView {
        RegistrationView(
            viewModel: .init(
                authorizationRepository: serviceDI.authorisationRepository,
                biometricService: serviceDI.biometricService,
                firstLaunchConfigurator: serviceDI.firstLaunchConfigurator
            ),
            isShowing: isShowing
        )
    }
    
    @MainActor
    func locationSelection(remoteServers: [RemoteVPNServer], selectedConnection: Connection?, onSelect: @escaping (Connection) -> Void) -> LocationSelectionView {
        let viewModel = LocationSelectionViewModel(
            profileRepository: serviceDI.profileRepository,
            routingRepository: serviceDI.routingRepository,
            remoteServers: remoteServers,
            selectedConnection: selectedConnection
        )
        return LocationSelectionView(viewModel: viewModel, onSelect: onSelect)
    }
    
    @MainActor
    func routingSelection<Item: LocationSelectedItem>(items: [Item], selectedItem: LocationItem? = nil, onSelect: @escaping (Item) -> Void) -> RoutingSelectionView<Item> {
        let locationItem = items.compactMap {$0 as? LocationItem }
        let viewModel = RoutingSelectionViewModel(items: locationItem, selectedItem: selectedItem)
        return RoutingSelectionView(viewModel: viewModel, onSelect: onSelect)
    }
    
    @MainActor
    func countrySelection(countries: [Country], selectedCountry: Country?, onSelect: @escaping (Country) -> Void) -> CountrySelectionView {
        let viewModel = CountrySelectionViewModel(countries: countries, selectedCountry: selectedCountry)
        return CountrySelectionView(viewModel: viewModel, onSelect: onSelect)
    }
    
    @MainActor
    func biometricSignIn() -> BiometricSignInView {
        let viewModel = BiometrictSignInViewModel(biometricService: serviceDI.biometricService, authorizationRepository: serviceDI.authorisationRepository)
        return BiometricSignInView(viewModel: viewModel)
    }
    
    @MainActor
    func debugView() -> DebugMenuView {
        DebugMenuView(viewModel: .init())
    }
    
    @MainActor
    func mainTabView() -> MainTabbedView {
#if os(macOS)
        MainTabbedView(
            dashboardViewModel: self.dashboardViewModel(),
            presentationDI: self
        )
#else
        MainTabbedView(
            dashboardViewModel: self.dashboardViewModel(),
            presentationDI: self
        )
#endif
        
    }
    
    @MainActor
    func enterCodeView() -> EnterCodeView {
        let viewModel = EnterCodeViewModel(codeRepository: serviceDI.codeRepository)
        return EnterCodeView(viewModel: viewModel)
    }

    @MainActor
    func routerSetupView() -> RouterSetupView {
        RouterSetupView(viewModel: RouterSetupViewModel(guide: self.serviceDI.routerSetupGuide))
    }

    @MainActor
    func referreView() -> ReferralView {
        let viewModel = ReferralViewModel(service: serviceDI.referralService)
        return ReferralView(viewModel: viewModel)
    }
    
    func routingRuleSettingsViewModel(model: UserRoutingModel?, isFirstLaunch: Bool) -> RoutingRuleSettingsViewModel {
        RoutingRuleSettingsViewModel(
            userRoutingModel: model,
            routingRepository: serviceDI.routingRepository,
            serverRepository: serviceDI.serverRepository,
            countryService: serviceDI.countryService,
            isFirstLaunch: isFirstLaunch
        )
    }
    
    @MainActor
    func routingRuleView(rule: UserRoutingModel? = nil, type: RoutingRuleView.TypeContent, isFirstLaunch: Bool = false) -> RoutingRuleView {
        RoutingRuleView(ruleViewModel: routingRuleSettingsViewModel(model: rule, isFirstLaunch: isFirstLaunch), typeContent: type)
    }
}
