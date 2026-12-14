import Foundation
import Combine

struct DirectionViewModel: Identifiable {
    var id: String { (coverageCountry?.isoCode ?? "") + (actorCountry?.isoCode ?? "") }
    
    var coverageCountry: Country?
    var actorCountry: Country?
    
    /// Transforms the view model into a domain RoutingDirection. Returns nil if any required field is missing.
    func toDO() -> Direction? {
        guard let coverage = coverageCountry, let actor = actorCountry else {
            return nil
        }
        return Direction(coverageCountry: coverage, actorCountry: actor)
    }
}

final class RoutingRuleSettingsViewModel: ObservableObject {
    
    enum Constants {
        static let allCountries: String = Loc.CustomRouting.allcountry
        static let directOut: String = "direct_out"
    }
    
    enum activitySelected {
        case mainServer, bypass, direction
    }
    
    @Published var routing: UserRoutingModel
    @Published var titleFieldViewModel = OneFieldViewModel(placeholder: "Enter rule name")
    
    @Published var isSavable = true
    @Published var isLoading = true
    @Published var isFirstLaunch: Bool
    
    private let routingRepository: RoutingRepositoryProtocol
    private let serverRepository: ServerRepositoryProtocol
    private let countryService: CountryServiceProtocol
    private var availableRoutes: AvailableRoutesResponseModel?
    private var selectedBypassIndex = 0
    private var selectedDirectionIndex = 0
    private var cancellables = [AnyCancellable]()
    
    @Published var bypass: [Country?] = [nil]
    @Published var directions: [DirectionViewModel] = [.init(coverageCountry: nil, actorCountry: nil)]
    
    init(
        userRoutingModel: UserRoutingModel?,
        routingRepository: RoutingRepositoryProtocol,
        serverRepository: ServerRepositoryProtocol,
        countryService: CountryServiceProtocol,
        isFirstLaunch: Bool = false
    ) {
        self.routingRepository = routingRepository
        self.serverRepository = serverRepository
        self.countryService = countryService
        self.isFirstLaunch = isFirstLaunch
        
        isSavable = userRoutingModel?.isSavable ?? false
        
        routing = userRoutingModel ?? .init(ruleNumber: routingRepository.currentRoutings.count + 1)
        
        titleFieldViewModel.text = routing.ruleName ?? ""
        availableRoutes = routingRepository.getAvailableRoutes()
        switch routing.bypassStrategy {
        case .allCountries:
            break
        case .countriesList(let array):
            if !array.isEmpty {
                bypass = array
            }
        }
        
        let mapDirections = routing.directions.map { DirectionViewModel(coverageCountry: $0.coverageCountry, actorCountry: $0.actorCountry) }
        if mapDirections.count > 0 {
            directions = mapDirections
        }
        titleFieldViewModel.$text.debounce(for: .milliseconds(500), scheduler: RunLoop.main).sink { [weak self] newValue in
            self?.routing.ruleName = newValue
            self?.syncRoutingModel()
            
        }.store(in: &cancellables)
        
        Task {
            await routingRepository.updateAvailableRoutes()
            await MainActor.run {
                isLoading = false
                availableRoutes = routingRepository.getAvailableRoutes()
            }
        }
    }
    
    func getServers() -> [RemoteVPNServer] {
        serverRepository.servers
    }
    
    func getSelectServer() -> LocationItem? {
        if let server = routing.mainServer {
            return .server(server, isPremium: server.isPremium, isSelected: true)
        } else {
            return nil
        }
    }
    
    func getServerSelectedStatus(serverID: String) -> Bool {
        serverID == getSelectServer()?.id
    }
    
    func getBypassSelectedStatus(countryID: String) -> Bool {
        countryID == getBypass()?.id
    }
    
    // MARK: - Server
    func didSelectRemoteServer(_ remoteServer: RemoteVPNServer) {
        if routing.bypassStrategy == .allCountries {
            routing.bypassStrategy = .countriesList([])
        }
        
        routing.mainServer = remoteServer
        
   
        directions.removeAll { $0.actorCountry == remoteServer.country }
        
        syncRoutingModel()
    }
    
    // MARK: - Exclusion
    func addBypass() {
        bypass.append(nil)
        syncRoutingModel()
    }
    
    func changeExclusion(index: Int, country: Country) {
        bypass[index] = country        
        directions.removeAll { $0.coverageCountry == country }

        syncRoutingModel()
    }
    
    func selectedBypass(index: Int) {
        selectedBypassIndex = index
    }
    
    func getBypass() -> LocationItem? {
        if let bypass = bypass[selectedBypassIndex] {
            return LocationItem.country(bypass, isSelected: false)
        } else {
            return nil
        }
    }
    
    func changeBypass(country: Country) {
        bypass[selectedBypassIndex] = country
        syncRoutingModel()
    }
    
    func selectedDirection(index: Int) {
        selectedDirectionIndex = index
    }
    
    func getDirection() -> DirectionViewModel {
        directions[selectedDirectionIndex]
    }
    
    func updateCoverageDirection(country: Country) {
        directions[selectedDirectionIndex].coverageCountry = country
        syncRoutingModel()
    }
    
    func updateActorDirection(country: Country) {
        directions[selectedDirectionIndex].actorCountry = country
        syncRoutingModel()
    }
    
    func onDeleteExclusion(index: Int) {
        bypass.remove(at: index)
        syncRoutingModel()
    }
    
    // MARK: - Direction
    func onDeleteDirection(index: Int) {
        directions.remove(at: index)
        syncRoutingModel()
    }
    
    func onCoverageCountryChange(index: Int, country: Country) {
        var direction = directions[index]
        direction.coverageCountry = country
        directions[index] = direction
        bypass.removeAll { $0 == country }
        
        syncRoutingModel()
    }
    
    func onDestinationCountryChange(index: Int, country: Country) {
        var direction = directions[index]
        direction.actorCountry = country
        directions[index] = direction
        syncRoutingModel()
    }
    
    func addDirection() {
        directions.append(.init())
        syncRoutingModel()
    }
    
    func didSelectExcludeAllServer() {
        routing.mainServer = nil
        routing.bypassStrategy = .allCountries
        syncRoutingModel()
    }
    
    // MARK: - Available Countries
    func availableExclusionCountries() -> [Country] {
        (availableRoutes?.directOutCountries ?? [])
            .filter { country in
                let isSelectedElsewhere = bypass.enumerated().contains { (i, selectedCountry) in
                    i != selectedBypassIndex && selectedCountry == country
                }
                return !isSelectedElsewhere
            }
    }
    
    func availableCoverageCountries() -> [Country] {
        let alreadyCoveredCountries = directions.removingIndex(selectedDirectionIndex)
            .compactMap { $0.coverageCountry }
        let availableCountries = availableRoutes?.directionCounties ?? []
        
        let resultSet = Set(availableCountries)
            .subtracting(alreadyCoveredCountries)
        
        return Array(resultSet)
    }
    
    func availableDestinationCountries() -> [Country] {
        guard let currentDirectionCountry = directions[selectedDirectionIndex].coverageCountry else {
            return []
        }
        
        guard let route = availableRoutes?.routes.first(where: { $0.country == currentDirectionCountry } ) else {
            return []
        }
        
        var destinations = route.destinations.compactMap { destination in
            if case let .country(country) = destination {
                return country
            }
            return nil
        }
        
        if let remoteServer = routing.mainServer {
            destinations = Array(Set(destinations).subtracting(Set([remoteServer.country])))
        }
        
        return destinations
    }
    
    // MARK: - Sync Model
    private func syncRoutingModel() {
        if routing.bypassStrategy != .allCountries {
            routing.bypassStrategy = .countriesList(bypass.compactMap { $0 })
        }
        
        routing.directions = directions.compactMap { $0.toDO() }
        isSavable = routing.isSavable && !directions.contains { $0.coverageCountry != nil && $0.actorCountry == nil}
    }
    
    // MARK: - Button Availability Checks
    func checkAvailableExclusionAddedButton() -> Bool {
        routing.bypassStrategy == .allCountries ||
        bypass.contains(nil) ||
        bypass.count == availableRoutes?.directOutCountries.count ?? 0
    }
    
    func checkAvailableDirectionAddedButton() -> Bool {
        directions.count == availableRoutes?.directionCounties.count ?? 0
    }
}

extension Array {
    func removingIndex(_ index: Int) -> [Element] {
        var copy = self
        if index >= 0 && index < copy.count {
            copy.remove(at: index)
        }
        return copy
    }
}
