import Combine

protocol RoutingRepositoryProtocol {
    var currentRoutingsPublisher: Published<[UserRoutingModel]>.Publisher { get }
    var currentRoutings: [UserRoutingModel] { get }
    
    func updateAvailableRoutes() async
    func getAvailableRoutes() -> AvailableRoutesResponseModel?
    
    func addUserRouting(_ routing: UserRoutingModel)
    func updateUserRouting(_ routing: UserRoutingModel)
    func deleteUserRouting(by routing: UserRoutingModel)
    func flushUserRouting()
}

var routingRulesStorage = DualityUserDefaults<[UserRoutingModel]>(GlobalConstants.routingRules, defaultValue: [])

final class RoutingRepository: RoutingRepositoryProtocol {
    @Published var currentRoutings: [UserRoutingModel] {
        didSet {
            routingRulesStorage.wrappedValue = currentRoutings
        }
    }
    
    var currentRoutingsPublisher: Published<[UserRoutingModel]>.Publisher { $currentRoutings }
    
    private var availableRoutes: AvailableRoutesResponseModel?
    private let routingService: RoutingServiceProtocol
    private let countryService: CountryServiceProtocol
    
    var cancellables = [AnyCancellable]()
    
    init(routingService: RoutingServiceProtocol, countryService: CountryServiceProtocol) {
        self.routingService = routingService
        self.countryService = countryService
        currentRoutings = routingRulesStorage.wrappedValue
        
        Task {
            await updateAvailableRoutes()
        }
    }
    
    func updateAvailableRoutes() async {
        do {
            availableRoutes = try await routingService.getAvailableList()
        } catch {
            availableRoutes = nil
        }
    }
    
    func getAvailableRoutes() -> AvailableRoutesResponseModel? {
        return availableRoutes
    }
    
    func addUserRouting(_ routing: UserRoutingModel) {
        currentRoutings.append(routing)
    }
    
    func updateUserRouting(_ routing: UserRoutingModel) {
        if let index = currentRoutings.firstIndex(where: { $0.id == routing.id }) {
            currentRoutings[index] = routing
        }
    }
    
    func deleteUserRouting(by routing: UserRoutingModel) {
        currentRoutings.removeAll { $0.id == routing.id }
    }
    
    func flushUserRouting() {
        currentRoutings = []
    }
    
    private func getServerCountryList(servers: [RemoteVPNServer]) -> [Country] {
        let result = servers
            .compactMap { $0.countryCode }
            .compactMap { Country(isoCode: $0) }
        return result
    }
    
}
