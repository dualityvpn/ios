import SwiftUI
import Combine
import NetworkLayer
import SubscriptionService
import CoreLayer
import UserNotifications
import Pulse

extension GlobalUserDefaults {
    static var selectedConnection = DualityUserDefaults<Connection?>(
        GlobalConstants.previousSelectedServer, defaultValue: nil
    )
    static var lastTunnelConfigUserDefaults = DualityUserDefaults<ConfigWithOutbound?>(GlobalConstants.tunnelConfigKey, defaultValue: nil)
}

@MainActor
final class DashboardViewModel: ObservableObject {
    var eventMonitor: Any?
    
    @Published var connectionStatus: ConnectionStatus = .disconnected
    @Published var selectedConnection: Connection? {
        didSet {
            selectedConnection.map {
                GlobalUserDefaults.selectedConnection.wrappedValue = $0
            }
        }
    }
    @Published var isLoading = false
    @Published var isRequestingAvailableServers = false
    @Published var isRequestingProfile = false
    @Published var isPremiumScreenOpened = false
    @Published var isReferralScreenOpened = false
    @Published var routingPresented = false
    @Published var locationSelectionPresented = false
    @Published var isFirstRoutingLaunch = false
    
    @Published var excludedCountry: String? = nil
    @Published var ip: String?
    @Published var fileURL: URL?
    @Published var profile: UserProfile?
    @Published var limits: NetworkLimits?
    @Published var shouldTrafficBeVisible: Bool?
    
    private(set) var availableServers = [RemoteVPNServer]()
    private let interactor = VPNInteractor.shared
    private var cancellables = [AnyCancellable]()
    private var timer: Timer?
    private let localTunnelConfigurationProvider = VPNInteractor.shared
    private let vpnConfigurationService: VPNConfigurationService
    private let clientService: ClientServiceProtocol
    private let authorizationRepository: AuthorizationRepository
    private let connectivityStateService: ConnectivityStateService
    private let profileRepository: ProfileRepositoryProtocol
    private let serverRepository: ServerRepositoryProtocol
    private let routingRepository: RoutingRepositoryProtocol
    private let shareManager: ShareManagerProtocol
    private let connectivityHostsService: ConnectivityHostsService
    private let clientRepository: ClientRepositoryProtocol
    private let subscriptionService: SubscriptionService
    let paywallPresentationService: PaywallPresentationService
    private let reviewPromptService: ReviewPromptServiceProtocol

    private var connectingTask: Task<Void, Error>?
    private var numberOfLogoutTaps = 0

    init(
        vpnConfigurationService: VPNConfigurationService,
        clientService: ClientServiceProtocol,
        authorizationRepository: AuthorizationRepository,
        connectivityStateService: ConnectivityStateService,
        profileRepository: ProfileRepositoryProtocol,
        serverRepository: ServerRepositoryProtocol,
        routingRepository: RoutingRepositoryProtocol,
        shareManager: ShareManagerProtocol,
        connectivityHostsService: ConnectivityHostsService,
        clientRepository: ClientRepositoryProtocol,
        subscriptionService: SubscriptionService,
        paywallPresentationService: PaywallPresentationService,
        reviewPromptService: ReviewPromptServiceProtocol
    ) {
        self.vpnConfigurationService = vpnConfigurationService
        self.clientService = clientService
        self.authorizationRepository = authorizationRepository
        self.connectivityStateService = connectivityStateService
        self.profileRepository = profileRepository
        self.serverRepository = serverRepository
        self.routingRepository = routingRepository
        self.shareManager = shareManager
        self.connectivityHostsService = connectivityHostsService
        self.selectedConnection = GlobalUserDefaults.selectedConnection.wrappedValue
        self.isFirstRoutingLaunch = GlobalUserDefaults.isFirstLaunchRoutingUserDefaults.wrappedValue
        self.clientRepository = clientRepository
        self.subscriptionService = subscriptionService
        self.paywallPresentationService = paywallPresentationService
        self.reviewPromptService = reviewPromptService

        // Set callback for auto-connect after paywall dismissal
        paywallPresentationService.onPaywallDismissed = { [weak self] in
            Task { @MainActor in
                do {
                    try await self?.performConnect()
                } catch {
                    self?.isLoading = false
                    self?.reviewPromptService.connectionFailed()
                    PresentationDI.shared.toastHandler.showAlert(error: error)
                }
            }
        }

        setupSubscription()
    }
    
    func serverSelected(server: Connection) {
        let isPremium = true
        
        switch server {
        case .rule:
            if !isPremium {
                isPremiumScreenOpened.toggle()
            } else {
                selectedConnection = server
            }
        case .remoteServer(let remoteVPNServer):
            if !isPremium, remoteVPNServer.isPremium {
                isPremiumScreenOpened.toggle()
            } else {
                selectedConnection = server
            }
        }
    }
    
    func showRouting() {
        routingPresented.toggle()
    }
    
    func showLocationSelected() {
        locationSelectionPresented.toggle()
    }
    
    func onAppear() {
        excludedCountry = GlobalUserDefaults.countrySelectedUserDefaults.wrappedValue
        isFirstRoutingLaunch = GlobalUserDefaults.isFirstLaunchRoutingUserDefaults.wrappedValue
        selectedConnection = GlobalUserDefaults.selectedConnection.wrappedValue
        if availableServers.isEmpty {
            searchForAvailableServers()
        }
        loadProfile()
        fetchNetworkLimits()
    }

    func loadProfile() {
        guard !isRequestingProfile else { return }
        isRequestingProfile = true

        let shouldShowErrorOnFailure = profileRepository.profile == nil
        Task {
            do {
                try await profileRepository.updateProfile()
                isRequestingProfile = false
            } catch {
                if shouldShowErrorOnFailure {
                    PresentationDI.shared.toastHandler.showAlert(error: error)
                }

                DispatchQueue.main.asyncAfter(deadline: .now() + 5) { [weak self] in
                    self?.isRequestingProfile = false
                    self?.loadProfile()
                }
            }
        }
    }
    
    func didTapPremium() {
        isPremiumScreenOpened.toggle()
    }
    
    func didTapConnect() {
        if let connectingTask {
            connectingTask.cancel()

            self.connectingTask = nil
            return
        }

        connectingTask = Task {
            do {
                switch connectionStatus {
                case .disconnected:
                    let isPremium = profile?.subscription.isPremium ?? false

                    // Free users: check if can connect or paywall will be shown
                    if !isPremium {
                        let canConnect = await paywallPresentationService.canPerformConnect()
                        if !canConnect {
                            // Paywall is showing, connect will happen on dismissal via callback
                            connectingTask = nil
                            return
                        }
                    }

                    // Proceed with connection (premium users or free users on even attempts)
                    try await performConnect()
                case .connecting:
                    return
                case .connected:
                    try await interactor.disconnect()
                }
                isLoading = false
                connectingTask = nil
            } catch let error  {
                defer {
                    isLoading = false
                    connectingTask = nil
                }
                
                // Cancelling a connection attempt is the user's choice, not a failure
                if !Task.isCancelled {
                    reviewPromptService.connectionFailed()
                }
                
                switch interactor.stateApp {
                case .active:
                    PresentationDI.shared.toastHandler.showAlert(error: error)
                case .background:
                    ServicesDI.shared.notificationService.sendError(error: error)
                case .inactive:
                    PresentationDI.shared.toastHandler.showAlert(error: error)
                    ServicesDI.shared.notificationService.sendError(error: error)
                }
                
                DispatchQueue.global().async {
                    collectConnectionDebugInfo { info in
                        logNonFatal(
                            "Dashboard disconnected issue + \(error.localizedDescription)",
                            info: info
                        )
                    }
                }
            }
        }
    }

    /// Performs the actual VPN connection - called directly or via paywall dismissal callback
    func performConnect() async throws {
        isLoading = true

        let config: ConfigWithOutbound
        switch selectedConnection {
        case let .rule(userRoutingModel, index):
            switch userRoutingModel.bypassStrategy {
            case .allCountries:
                guard let randomServer = availableServers.randomElement() else {
                    isLoading = false
                    PresentationDI.shared.toastHandler.showAlert(text: "No available servers")
                    return
                }
                config = try await vpnConfigurationService.getServerConfig(randomServer, routing: userRoutingModel)
            case .countriesList:
                guard let remoteServer = userRoutingModel.mainServer else {
                    isLoading = false
                    PresentationDI.shared.toastHandler.showAlert(text: "Please reconfigure your routing. Something went wrong")
                    return
                }
                config = try await vpnConfigurationService.getServerConfig(
                    remoteServer,
                    routing: userRoutingModel
                )
            }
        case .remoteServer(let remoteVPNServer):
            config = try await vpnConfigurationService.getServerConfig(
                remoteVPNServer,
                routing: GlobalUserDefaults.countrySelectedUserDefaults.wrappedValue
                    .flatMap { Country(isoCode: $0) }
                    .map { UserRoutingModel.directOutSingleCountry(country: $0) }
            )
        case .none:
            isLoading = false
            PresentationDI.shared.toastHandler.showAlert(text: Loc.Notification.Message.serverNoSelected)
            return
        }

        try await interactor.connect(config: config, fromShortCut: false)
        GlobalUserDefaults.lastTunnelConfigUserDefaults.wrappedValue = config
        isLoading = false
        if interactor.connectionStatus.isConnected {
            reviewPromptService.connectionSucceeded()
        }
    }

    func changeStateApp(state: ScenePhase) {
        switch state {
        case .background:
            interactor.stateApp = .background
        case .inactive:
            interactor.stateApp = .inactive
        case .active:
            interactor.stateApp = .active
            searchForAvailableServers()
        @unknown default:
            break
        }
    }
    
    private func loadGeo() {
        Task { @MainActor in
            do {
                self.ip = try await clientService.getConnectionLocation().ipAddress
            } catch {
                self.ip = nil
            }
        }
    }
    
    private func searchForAvailableServers() {
        if selectedConnection == nil {
            isRequestingAvailableServers = true
        }
        
        let shouldShowErrorOnFailure = serverRepository.servers.isEmpty
        Task {
            do {
                try await serverRepository.updateServers()
                isRequestingAvailableServers = false
            } catch {
                if shouldShowErrorOnFailure {
                    PresentationDI.shared.toastHandler.showAlert(error: error)
                }

                connectivityHostsService.requestNewConfiguration()
                DispatchQueue.main.asyncAfter(deadline: .now() + 5) { [weak self] in
                    self?.searchForAvailableServers()
                }
            }
        }
    }
    
    private func checkAvailableServersLogic() {
        switch selectedConnection {
        case .rule:
            break
        case .remoteServer(let remoteVPNServer):
            if let _ = availableServers.first(where: { $0.id == remoteVPNServer.id }) {
                // Good!
            } else {
                fallthrough
            }
        case nil:
            availableServers
                .firstServer(premiumAccess: profileRepository.profile?.subscription.accessLevel.isNotNil ?? false)
                .map { selectedConnection = .remoteServer($0) }
        }
    }
    
    private func setupSubscription() {
        interactor.connectionStatusPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] status in
                withAnimation(.smooth) {
                    self?.connectionStatus = status
                }
            }.store(in: &cancellables)
        
        profileRepository.profilePublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] profile in
                self?.profile = profile
            }.store(in: &cancellables)
        

        routingRepository.currentRoutingsPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] newRoutings in
                switch self?.selectedConnection {
                case let .rule(userRoutingModel, index):
                    if let routing = newRoutings.first(where: { $0.id == userRoutingModel.id }) {
                        self?.selectedConnection = .rule(routing, index: index)
                    } else if let firstRouting = newRoutings.first  {
                        self?.selectedConnection = .rule(firstRouting, index: index)
                    } else {
                        self?.availableServers.first.map {
                            self?.selectedConnection = .remoteServer($0)
                        }
                    }
                case .remoteServer, .none:
                    break
                }
            }.store(in: &cancellables)
        
        serverRepository.serversPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] servers in
                self?.availableServers = servers.sorted { $0.location ?? "" < $1.location ?? "" }
                self?.checkAvailableServersLogic()
            }.store(in: &cancellables)
    
        Publishers.CombineLatest3(
            profileRepository.networkLimitsPublisher,
            subscriptionService.$subscriptionProfile,
            clientRepository.clientFeaturesPublisher.map { $0?.trafficLimits ?? false }
        )
        .removeDuplicates(by: { old, new in
            return old.0 == new.0   // networkLimits
            && old.1 == new.1   // subscriptionProfile
            && old.2 == new.2   // trafficLimits flag
        })
        .debounce(for: .milliseconds(500), scheduler: RunLoop.main)
        .receive(on: DispatchQueue.main)
        .sink { [weak self] limits, _, trafficLimits in
            guard let self = self else { return }
            
            self.limits = limits
            print("Limits: \(limits)")
            self.shouldTrafficBeVisible = trafficLimits && limits?.limits.maxUsage != nil
        }
        .store(in: &cancellables)
        
        NotificationCenter.default.addObserver(forName: .endpointUpdate, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor [weak self] in self?.searchForAvailableServers() }
        }
        
        interactor
            .connectionStatusPublisher
            .removeDuplicates()
            .debounce(for: .seconds(0.5), scheduler: DispatchQueue.main)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] status in
                switch status {
                case .connecting: break
                case .connected, .disconnected:
                    self?.loadGeo()
                    self?.fetchNetworkLimits()
                }
            }.store(in: &cancellables)
    }
    
    private func clearTapCounter() {
        numberOfLogoutTaps = 0
    }

    private func fetchNetworkLimits() {
        Task {
            do {
                try await profileRepository.updateLimits()
            } catch {
                print(error)
            }
        }
    }
}


extension Error {
    var addingLeafLogs: [String: String] {
        let leafLogs = try? tail(of: GlobalConstants.XTLSLogs.errorLogURL, lines: 130)
        
        return [
            "error": localizedDescription,
            "leaf.log": leafLogs ?? ""
        ]
    }
}


private extension Array where Element == RemoteVPNServer {
    func firstServer(premiumAccess: Bool) -> RemoteVPNServer? {
        if premiumAccess {
            first { $0.isPremium == true }
        } else {
            filter { !$0.isPremium }.first
        }
    }
}

extension Double {
    func asString(style: DateComponentsFormatter.UnitsStyle) -> String {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.hour, .minute, .second]
        formatter.unitsStyle = style
        formatter.zeroFormattingBehavior = .pad
        return formatter.string(from: self) ?? ""
    }
}

extension SubscriptionServiceError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .networkError:
            return Loc.Subscription.errorNetwork
        case .serverError:
            return Loc.Subscription.errorServer
        case .invalidProduct:
            return Loc.Subscription.errorInvalidProduct
        case .paymentFailed:
            return Loc.Subscription.errorPaymentFailed
        case .validationFailed:
            return Loc.Subscription.errorValidationFailed
        case .productFetchFailed:
            return Loc.Subscription.errorProductFetchFailed
        case .restorePurchasesFailed:
            return Loc.Subscription.errorRestorePurchasesFailed
        }
    }
}
