import Foundation

/// Represents a specific routing assignment: a country and the server code to use.
struct Direction: Codable, Equatable, Identifiable {
    var id: String { coverageCountry.isoCode }
    
    let coverageCountry: Country
    let actorCountry: Country
}

struct UserRoutingModel: Codable, Equatable, Identifiable {
    internal init(id: String = UUID().uuidString, index: Int, ruleName: String? = nil, mainServer: RemoteVPNServer? = nil, bypassStrategy: UserRoutingModel.ByPassStrategy = .countriesList([]), directions: [Direction], isActive: Bool = false) {
        self.id = id
        self.index = index
        self.ruleName = ruleName
        self.mainServer = mainServer
        self.bypassStrategy = bypassStrategy
        self.directions = directions
        self.isActive = isActive
    }
    
    enum ByPassStrategy: Codable, Equatable {
        case allCountries
        case countriesList([Country])
    }
    var id: String = UUID().uuidString
    var ruleName: String?
    var mainServer: RemoteVPNServer?
    var bypassStrategy: ByPassStrategy
    var directions: [Direction]
    let index: Int
    
    /// Whether this rule is currently active. Need for UserDefaults
    var isActive: Bool = false
    
    var selectedServer: ServerDropdownItem? {
        switch bypassStrategy {
        case .allCountries:
            return .excludeAll
        case .countriesList:
            return mainServer.map(ServerDropdownItem.server)
        }
    }
}

extension UserRoutingModel {
    var isSavable: Bool {
        guard let _ = ruleName else { return false }
        switch bypassStrategy {
        case .countriesList(let countries):
            return (!countries.isEmpty || !directions.isEmpty) && mainServer != nil
        case .allCountries:
            return !directions.isEmpty
        }
    }
}

extension UserRoutingModel {
    init(ruleNumber: Int) {
        self.init(
            index: ruleNumber,
            ruleName: "\(Loc.CustomRouting.rule) \(ruleNumber)",
            mainServer: nil,
            directions: []
        )
    }
}

extension UserRoutingModel {
    var routing: RoutingRequestModel? {
        var routeMap: [String: String] = [:]
        let mode: RoutingRequestModel.Mode
        
        switch bypassStrategy {
        case .countriesList(let countries):
            for country in countries {
                routeMap[country.isoCode.uppercased()] = "direct_out"
            }
            mode = .inclusive
        case .allCountries:
            mode = .exclusive
        }
        
        for direction in directions {
            routeMap[direction.coverageCountry.isoCode.uppercased()] = direction.actorCountry.isoCode.uppercased()
        }
        
        return RoutingRequestModel(mode: mode, geo: routeMap)
    }
    
    static func directOutSingleCountry(country: Country) -> UserRoutingModel {
        UserRoutingModel(
            id: "",
            index: 3,
            ruleName: "",
            mainServer: nil,
            bypassStrategy: .countriesList([country]),
            directions: [],
            isActive: true
        )
    }
}
