import Foundation
import Network
import Darwin

/// The address a socket dials to reach an IPv4 server on the network the device is on now.
protocol ServerAddressResolverProtocol {
    func dialAddress(for address: IPv4Address) -> String
}

/// Passes the IPv4 literal through `getaddrinfo` without `AI_NUMERICHOST`. On an IPv6-only network
/// with NAT64 the system synthesizes the IPv6 address from the network's NAT64 prefix; elsewhere it
/// returns the literal. No DNS query is made for a literal: libinfo parses it and asks libnetwork
/// for the NAT64 prefixes (`_gai_nat64_synthesis` in Apple's Libinfo). The first answer is used.
struct SystemServerAddressResolver: ServerAddressResolverProtocol {
    func dialAddress(for address: IPv4Address) -> String {
        let literal = "\(address)"
        var hints = addrinfo()
        hints.ai_family = AF_UNSPEC
        hints.ai_socktype = SOCK_STREAM
        hints.ai_protocol = IPPROTO_TCP
        hints.ai_flags = 0 // Not AI_NUMERICHOST: that would skip the NAT64 synthesis.
        var result: UnsafeMutablePointer<addrinfo>?
        defer { result.map { freeaddrinfo($0) } }

        guard getaddrinfo(literal, nil, &hints, &result) == 0,
              let first = result?.pointee,
              first.ai_family == AF_INET6,
              let socketAddress = first.ai_addr else {
            return literal
        }
        var ipv6 = socketAddress.withMemoryRebound(to: sockaddr_in6.self, capacity: 1) { $0.pointee.sin6_addr }
        var buffer = [CChar](repeating: 0, count: Int(INET6_ADDRSTRLEN))
        guard inet_ntop(AF_INET6, &ipv6, &buffer, socklen_t(buffer.count)) != nil else { return literal }
        return String(cString: buffer)
    }
}

/// One server entry of a Trojan outbound (`settings.servers[]`), the part read here.
/// `ip_address` is optional: older backends and configurations saved before it existed lack it.
struct TrojanServerEndpoint: Decodable {
    let address: String
    let ipAddress: String?

    enum CodingKeys: String, CodingKey {
        case address
        case ipAddress = "ip_address"
    }
}

/// With the kill switch on (`includeAllNetworks`), the system drops the DNS queries made for the
/// tunnel's own connections, so Xray cannot resolve its server's host name. The backend sends the
/// server's IPv4 address as `ip_address` next to the name, on every outbound the client dials
/// itself; this puts it in `address`. `serverName` and the WebSocket host are left as they are,
/// so TLS and HTTP still name the host. Without the kill switch, or without `ip_address`, the
/// configuration is not touched.
struct ServerAddressRewriter {
    private let resolver: ServerAddressResolverProtocol

    init(resolver: ServerAddressResolverProtocol = SystemServerAddressResolver()) {
        self.resolver = resolver
    }

    /// Rewrites the server addresses of `configuration` in place.
    /// - Returns: How many server entries now dial an address instead of a name.
    @discardableResult
    func apply(to configuration: inout [String: Any], killSwitchEnabled: Bool) -> Int {
        guard killSwitchEnabled, var outbounds = configuration["outbounds"] as? [[String: Any]] else { return 0 }

        var rewritten = 0
        for outboundIndex in outbounds.indices {
            guard var settings = outbounds[outboundIndex]["settings"] as? [String: Any],
                  var servers = settings["servers"] as? [[String: Any]] else { continue }
            for serverIndex in servers.indices {
                guard let address = ipv4Address(of: servers[serverIndex]) else { continue }
                servers[serverIndex]["address"] = resolver.dialAddress(for: address)
                rewritten += 1
            }
            settings["servers"] = servers
            outbounds[outboundIndex]["settings"] = settings
        }
        configuration["outbounds"] = outbounds
        return rewritten
    }

    private func ipv4Address(of server: [String: Any]) -> IPv4Address? {
        guard JSONSerialization.isValidJSONObject(server),
              let data = try? JSONSerialization.data(withJSONObject: server),
              let endpoint = try? JSONDecoder().decode(TrojanServerEndpoint.self, from: data),
              let ipAddress = endpoint.ipAddress else {
            return nil
        }
        return IPv4Address(ipAddress)
    }
}
