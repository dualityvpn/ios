import Foundation
import Combine

@MainActor
final class NetworkPrivacyViewModel: ObservableObject {

    @Published var selectedCountry: Country?
    @Published var isLoading: Bool = false
    @Published var routing: UserRoutingModel?

    lazy var routingSettings = OneSwitchViewModel(
        text: Loc.Network.Routing.title,
        description: Loc.Network.Routing.description,
        isOn: GlobalUserDefaults.countrySelectedUserDefaults.wrappedValue != nil
    )

    lazy var killSwitchSettings = OneSwitchViewModel(
        text: Loc.Settings.KillSwitch.title,
        description: Loc.Settings.KillSwitch.description,
        isOn: GlobalUserDefaults.killSwitchEnabled.wrappedValue
    )

    let countryService: CountryServiceProtocol
    private let clientService: ClientServiceProtocol
    private var cancellables = [AnyCancellable]()
    private let routingRepository: RoutingRepositoryProtocol

    /// The country the backend's touch endpoint reports for the device while the tunnel is down.
    /// `nil` while it is being resolved and when it is unknown (the request failed or the backend
    /// answered `UNKNOWN`): the switch then cannot be turned on, so no rule is made for a guessed
    /// country. Dropped while connected, because the backend would see the server's address.
    private var detectedCountry: Country?
    private var detectionTask: Task<Void, Never>?

    private var deleteIndex = 0
    private var deleteType: RoutingType = .direction

    init(clientService: ClientServiceProtocol, routingRepository: RoutingRepositoryProtocol, countryService: CountryServiceProtocol) {
        self.clientService = clientService
        self.routingRepository = routingRepository
        self.countryService = countryService
        self.routing = routingRepository.currentRoutings.first

        refreshAvailability()
        setupSubscription()
        setupKillSwitch()
    }

    /// The country saved when the switch was turned on wins; otherwise the detected one.
    func refreshAvailability() {
        if let userSelectedCountryCode = GlobalUserDefaults.countrySelectedUserDefaults.wrappedValue {
            selectedCountry = Country(isoCode: userSelectedCountryCode.lowercased())
        } else {
            selectedCountry = detectedCountry
        }
        isLoading = selectedCountry == nil && detectionTask != nil

        let isDisconnected = VPNInteractor.shared.currentVPNService.connectionStatus == .disconnected
        routingSettings.isEnabled = selectedCountry != nil && isDisconnected
    }

    func bind() {
        routingSettings.$isOn.sink { [weak self] isOn in
            guard let self else { return }

            if isOn {
                if let selectedCountry {
                    GlobalUserDefaults.countrySelectedUserDefaults.wrappedValue = selectedCountry.isoCode.lowercased()
                }
            } else {
                GlobalUserDefaults.countrySelectedUserDefaults.wrappedValue = nil
                refreshAvailability()
                loadGeo()
            }
        }.store(in: &cancellables)

        VPNInteractor.shared.connectionStatusPublisher.sink { [weak self] status in
            guard let self else { return }

            if status != .disconnected {
                detectionTask?.cancel()
                detectionTask = nil
                detectedCountry = nil
            }
            refreshAvailability()
            loadGeo()
        }.store(in: &cancellables)
    }

    /// Asks the backend for the device's country. Runs only while the tunnel is down and only
    /// while the device's country has not been detected yet.
    func loadGeo() {
        guard detectedCountry == nil,
              detectionTask == nil,
              VPNInteractor.shared.currentVPNService.connectionStatus == .disconnected else {
            return
        }

        detectionTask = Task { @MainActor [weak self, clientService] in
            let country = try? await clientService.getConnectionLocation().country
            guard let self, !Task.isCancelled else { return }

            detectionTask = nil
            detectedCountry = country
            refreshAvailability()
        }
        refreshAvailability()
    }

    /// Subscribed once, here and not in `bind()`, so one change of the switch reconnects the tunnel once.
    private func setupKillSwitch() {
        killSwitchSettings.$isOn
            .dropFirst()
            .removeDuplicates()
            .sink { isOn in
                GlobalUserDefaults.killSwitchEnabled.wrappedValue = isOn
                Task {
                    do {
                        try await VPNInteractor.shared.applyKillSwitchSetting()
                    } catch {
                        logError(message: "Kill switch setting not applied", error: error)
                    }
                }
            }.store(in: &cancellables)
    }

    private func setupSubscription() {
        routingRepository.currentRoutingsPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] routing in
                self?.routing = routing.first
            }.store(in: &cancellables)
    }
}
