import Foundation

struct GroupConfig: Codable {
    let groupID: String
    let dns: [String]? = nil
    let routing: RoutingRequestModel?
    
    enum CodingKeys: String, CodingKey {
        case groupID = "group_id"
        case dns
        case routing
    }
}

struct RoutingRequestModel: Codable {
    init(mode: Mode? = nil, geo: [String : String]) {
        self.mode = mode
        self.geo = geo
    }
    
    enum Mode: String, Codable {
        case exclusive
        case inclusive
    }
    
    let mode: Mode?
    let geo: [String: String]
}
