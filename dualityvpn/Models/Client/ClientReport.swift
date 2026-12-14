import Foundation

struct ClientReport: Encodable {
    let platform: String
    let description: String
    let configId: String
    
    enum CodingKeys: String, CodingKey {
        case platform
        case description
        case configId = "config_id"
    }
}
