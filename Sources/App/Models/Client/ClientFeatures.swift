import Foundation

struct ClientFeatures: Codable, Equatable {
    let routing: Bool
    let trafficLimits: Bool
    
    enum CodingKeys: String, CodingKey {
        case routing
        case trafficLimits = "traffic_limits"
    }
}

extension ClientFeatures: NetworkMockable {
    static var networkMock: ClientFeatures {
        .init(routing: true, trafficLimits: true)
    }
}
