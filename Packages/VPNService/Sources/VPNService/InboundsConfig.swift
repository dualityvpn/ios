import Foundation

struct InboundsConfig: Codable {
    struct Sniffing: Codable {
        let enabled: Bool
        let destOverride: [String]
    }
    
    struct Settings: Codable {
        var udp: Bool?
        var auth: String?
        
        init(udp: Bool? = nil, auth: String? = nil) {
            self.udp = udp
            self.auth = auth
        }
    }
    
    let listen: String
    let `protocol`: String
    let settings: Settings
    let port: Int
    let tag: String
    let sniffing: Sniffing?
    
    static func socksConfig(port: Int) -> InboundsConfig {
        return InboundsConfig(
            listen: "127.0.0.1",
            protocol: "socks",
            settings: Settings(udp: true, auth: "noauth"),
            port: port,
            tag: "socks-in",
            sniffing: Sniffing(enabled: true, destOverride: ["http", "tls"])
        )
    }
    
    static func httpConfig(port: Int) -> InboundsConfig {
        return InboundsConfig(
            listen: "127.0.0.1",
            protocol: "http",
            settings: Settings(),
            port: port,
            tag: "http-in",
            sniffing: nil
        )
    }
}
