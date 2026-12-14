import Foundation

// Define an enum for RouteOption which can be either a direct route or a country.
enum RouteResponseOption: Codable, Equatable, Hashable {
    case directOut
    case country(Country)
    
    // Custom decoding: if the string is "direct_out", assign .directOut,
    // otherwise create a Country with the string as the countryCode.
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let value = try container.decode(String.self)
        if value == "direct_out" {
            self = .directOut
        } else {
            self = .country(Country(isoCode: value))
        }
    }
    
    // Custom encoding: encode as "direct_out" for .directOut, or as the countryCode string for .country.
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .directOut:
            try container.encode("direct_out")
        case .country(let country):
            try container.encode(country.isoCode)
        }
    }
}

// Each Route associates a Country with its destination routes (now as a Set).
struct RouteResponseModel: Codable, Equatable {
    init(country: Country, destinations: Set<RouteResponseOption>) {
        self.country = country
        self.destinations = destinations
    }
    
    let country: Country
    let destinations: Set<RouteResponseOption>
}

// AvailableRoutes decodes/encodes from a JSON object where the "routes" key contains
// a dictionary with country codes as keys and arrays of strings as values.
struct AvailableRoutesResponseModel: Codable, Equatable, NetworkMockable {
    init(routes: [RouteResponseModel]) {
        self.routes = routes
    }
    
    var routes: [RouteResponseModel]
    
    private enum CodingKeys: String, CodingKey {
        case routes
    }
    
    // Custom initializer decodes the dictionary into an array of Route objects.
    // The JSON array for each key is decoded as a Set<RouteOption>.
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let routesDict = try container.decode([String: Set<RouteResponseOption>].self, forKey: .routes)
        self.routes = routesDict.map { (countryCode, destinations) in
            RouteResponseModel(country: Country(isoCode: countryCode), destinations: destinations)
        }
    }
    
    // Custom encoder converts the array of Route objects back into a dictionary.
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        let routesDict = Dictionary(uniqueKeysWithValues: routes.map { route in
            (route.country.isoCode, route.destinations)
        })
        try container.encode(routesDict, forKey: .routes)
    }
}

extension AvailableRoutesResponseModel {
    var directOutCountries: [Country] {
        routes
            .filter { $0.destinations.contains(.directOut) }
            .map { $0.country }
    }
    
    var directionCounties: [Country] {
        routes
            .filter { $0.destinations.contains { $0 != .directOut } }
            .map { $0.country }
    }
}


extension AvailableRoutesResponseModel {
    static var networkMock: Self {
        // Create some mock data
        let routes: [RouteResponseModel] = [
            RouteResponseModel(
                country: Country(isoCode: "RU"),
                destinations: [
                    .directOut,
                    .country(Country(isoCode: "SG")),
                    .country(Country(isoCode: "TR"))
                ]
            ),
            RouteResponseModel(
                country: Country(isoCode: "SG"),
                destinations: [
                    .directOut,
                    .country(Country(isoCode: "RU"))
                ]
            ),
            RouteResponseModel(
                country: Country(isoCode: "TR"),
                destinations: [
                    .directOut,
                    .country(Country(isoCode: "SG"))
                ]
            )
        ]
        
        return AvailableRoutesResponseModel(routes: routes)
    }
}

