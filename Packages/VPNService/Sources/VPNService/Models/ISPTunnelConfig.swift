import Foundation

public struct ISPTunnelConfig {
    public let rid: UInt16
    public let ipv4Address: String
    public let ipv4SubnetMask: String
    public let ipv6Address: String
    public let ipv6NetworkPrefixLength: NSNumber
    public let dnsServers: [String]
    public let tunnelRemoteAddress: String
    public let sslCertFileName: String
    
    public init(
        rid: UInt16,
        ipv4Address: String,
        ipv4SubnetMask: String,
        ipv6Address: String,
        ipv6NetworkPrefixLength: NSNumber,
        dnsServers: [String],
        tunnelRemoteAddress: String,
        sslCertFileName: String
    ) {
        self.rid = rid
        self.ipv4Address = ipv4Address
        self.ipv4SubnetMask = ipv4SubnetMask
        self.ipv6Address = ipv6Address
        self.ipv6NetworkPrefixLength = ipv6NetworkPrefixLength
        self.dnsServers = dnsServers
        self.tunnelRemoteAddress = tunnelRemoteAddress
        self.sslCertFileName = sslCertFileName
    }
}

public extension ISPTunnelConfig {
    static let `default` = ISPTunnelConfig(
        rid: 1,
        ipv4Address: "10.10.0.2",
        ipv4SubnetMask: "255.255.255.0",
        // A unique local address (fd00::/8): only the TUN interface has it. Its address-selection
        // label (RFC 6724) differs from a global IPv6 destination's, so the system prefers IPv4.
        ipv6Address: "fd00:10:10::2",
        ipv6NetworkPrefixLength: 64,
        dnsServers: [
            "8.8.4.4",
            "1.1.1.1"
        ],
        tunnelRemoteAddress: "10.10.0.1",
        sslCertFileName: "cacert.pem"
    )
}
