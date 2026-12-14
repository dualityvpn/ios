import Foundation

/// One server of Xray's `dns.servers` (its `NameServerObject`, the part written here).
struct BuiltInDNSServer: Encodable, Equatable {
    let address: String
    /// Per query; Xray's default is 4000. Xray asks the servers in turn and `freedom` tries a
    /// connection 5 times, so a resolver that drops packets costs 2 x 2 s per attempt, 20 s at
    /// most per connection; a refused or unreachable one fails at once.
    let timeoutMs: Int
}

/// The `dns` section this app gives Xray with the kill switch on (Xray's `DnsObject`, the part
/// written here). Each server is DNS over HTTPS addressed by an IP literal, so no lookup is needed
/// to reach it, in `+local` mode, so Xray dials it with its system dialer (the sockets
/// `XraySocketBinder` pins to the physical interface) instead of through the routing rules.
/// With servers listed, Xray never adds the system resolver (`localhost`) as a fallback.
struct BuiltInDNSSection: Encodable, Equatable {
    let servers: [BuiltInDNSServer]
    /// `UseIPv4`: only A records. The servers are dialled by IPv4 (`ServerAddressRewriter`) and
    /// direct connections use `ForceIPv4` (`BuiltInDNSRewriter.directDomainStrategy`).
    let queryStrategy: String

    /// Cloudflare and Google. Both certificates name the IP address, so TLS verifies without a name.
    static let killSwitch = BuiltInDNSSection(
        servers: [
            BuiltInDNSServer(address: "https+local://1.1.1.1/dns-query", timeoutMs: 2000),
            BuiltInDNSServer(address: "https+local://8.8.8.8/dns-query", timeoutMs: 2000),
        ],
        queryStrategy: "UseIPv4"
    )
}

/// With the kill switch on (`includeAllNetworks`), the system drops the DNS queries made for the
/// tunnel's own connections: a `getaddrinfo` from Xray hangs for 30 s. Xray resolves names itself
/// for the connections it makes outside the VPN server: the hosts the backend routes to
/// `direct_out` (its API hosts, the user's Bypass countries), and for an IP rule (`geoip:`) under
/// `domainStrategy: IPOnDemand`. This gives Xray its own resolver for them and makes every
/// `freedom` outbound resolve with it and fail rather than fall back to the system resolver.
/// Without the kill switch the configuration is not touched.
struct BuiltInDNSRewriter {
    /// Xray's freedom `domainStrategy`: resolve with the built-in DNS, IPv4 only, and fail the
    /// connection if that fails. `UseIP*` would fall back to the system resolver.
    static let directDomainStrategy = "ForceIPv4"

    private let section: BuiltInDNSSection

    init(section: BuiltInDNSSection = .killSwitch) {
        self.section = section
    }

    /// Rewrites `configuration` in place: sets the servers and query strategy of its `dns` section
    /// (other keys of a section the backend sent, such as `hosts`, are kept) and the domain
    /// strategy of each `freedom` outbound.
    /// - Returns: How many freedom outbounds now resolve with the built-in DNS.
    @discardableResult
    func apply(to configuration: inout [String: Any], killSwitchEnabled: Bool) throws -> Int {
        guard killSwitchEnabled else { return 0 }

        var dns = configuration["dns"] as? [String: Any] ?? [:]
        dns.merge(try section.toDictionary()) { _, injected in injected }
        configuration["dns"] = dns

        guard var outbounds = configuration["outbounds"] as? [[String: Any]] else { return 0 }
        var rewritten = 0
        for index in outbounds.indices where outbounds[index]["protocol"] as? String == "freedom" {
            var settings = outbounds[index]["settings"] as? [String: Any] ?? [:]
            // Xray reads `targetStrategy` before `domainStrategy` (infra/conf/freedom.go).
            settings["targetStrategy"] = nil
            settings["domainStrategy"] = Self.directDomainStrategy
            outbounds[index]["settings"] = settings
            rewritten += 1
        }
        configuration["outbounds"] = outbounds
        return rewritten
    }
}
