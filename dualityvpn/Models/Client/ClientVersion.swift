import Foundation

struct ClientVersion: Codable {
    let latestVersion: String
    let supportedVersion: String
    
    enum CodingKeys: String, CodingKey {
        case latestVersion = "latest_version"
        case supportedVersion = "supported_version"
    }
}

extension ClientVersion: NetworkMockable {
    static var networkMock: ClientVersion {
        .init(latestVersion: "1.0", supportedVersion: "2.0")
    }
}

struct PlatformRequestModel: Codable {
    let platform: String
    let configId: String?

    enum CodingKeys: String, CodingKey {
        case platform
        case configId = "config_id"
    }
}
