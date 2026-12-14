import XCTest
import Network
@testable import VPNService

/// `ServerAddressRewriter`: with the kill switch on, a server with `ip_address` is dialled by
/// address; everything else in the configuration stays as the backend sent it.
final class ServerAddressRewriterTests: XCTestCase {

    /// Resolver stub: returns a fixed answer and records what it was asked.
    private final class StubResolver: ServerAddressResolverProtocol {
        let answer: (IPv4Address) -> String
        private(set) var asked: [IPv4Address] = []
        init(answer: @escaping (IPv4Address) -> String = { "\($0)" }) { self.answer = answer }
        func dialAddress(for address: IPv4Address) -> String {
            asked.append(address)
            return answer(address)
        }
    }

    private func trojanOutbound(tag: String, host: String, ipAddress: String?, via proxy: String? = nil) -> [String: Any] {
        var server: [String: Any] = ["address": host, "port": 443, "password": "example", "email": "example"]
        if let ipAddress { server["ip_address"] = ipAddress }
        var outbound: [String: Any] = [
            "protocol": "trojan",
            "tag": tag,
            "settings": ["servers": [server]],
            "streamSettings": [
                "network": "ws",
                "security": "tls",
                "tlsSettings": ["serverName": host],
                "wsSettings": ["path": "/ws", "host": host, "headers": ["Host": host]],
            ],
        ]
        if let proxy { outbound["proxySettings"] = ["tag": proxy, "transportLayer": true] }
        return outbound
    }

    private func configuration(_ outbounds: [[String: Any]]) -> [String: Any] {
        ["config_id": "example", "outbounds": outbounds + [["protocol": "freedom", "tag": "direct_out", "settings": [:]]]]
    }

    private func outbound(_ configuration: [String: Any], tag: String) -> [String: Any] {
        let outbounds = configuration["outbounds"] as? [[String: Any]] ?? []
        return outbounds.first { $0["tag"] as? String == tag } ?? [:]
    }

    private func server(_ outbound: [String: Any]) -> [String: Any] {
        ((outbound["settings"] as? [String: Any])?["servers"] as? [[String: Any]])?.first ?? [:]
    }

    func testFieldAbsentKeepsName() {
        let original = configuration([trojanOutbound(tag: "straight_de_1", host: "de-01.example.com", ipAddress: nil)])
        var config = original
        let resolver = StubResolver()

        let count = ServerAddressRewriter(resolver: resolver).apply(to: &config, killSwitchEnabled: true)

        XCTAssertEqual(count, 0)
        XCTAssertTrue(resolver.asked.isEmpty)
        XCTAssertEqual(NSDictionary(dictionary: config), NSDictionary(dictionary: original))
    }

    func testKillSwitchOffKeepsName() {
        let original = configuration([trojanOutbound(tag: "straight_de_1", host: "de-01.example.com", ipAddress: "203.0.113.10")])
        var config = original
        let resolver = StubResolver()

        let count = ServerAddressRewriter(resolver: resolver).apply(to: &config, killSwitchEnabled: false)

        XCTAssertEqual(count, 0)
        XCTAssertTrue(resolver.asked.isEmpty)
        XCTAssertEqual(NSDictionary(dictionary: config), NSDictionary(dictionary: original))
    }

    func testKillSwitchOnDialsAddressAndKeepsServerNameAndHost() {
        var config = configuration([trojanOutbound(tag: "straight_de_1", host: "de-01.example.com", ipAddress: "203.0.113.10")])

        let count = ServerAddressRewriter(resolver: StubResolver()).apply(to: &config, killSwitchEnabled: true)

        XCTAssertEqual(count, 1)
        let direct = outbound(config, tag: "straight_de_1")
        XCTAssertEqual(server(direct)["address"] as? String, "203.0.113.10")
        XCTAssertEqual(server(direct)["ip_address"] as? String, "203.0.113.10")
        XCTAssertEqual(server(direct)["port"] as? Int, 443)
        let stream = direct["streamSettings"] as? [String: Any]
        XCTAssertEqual((stream?["tlsSettings"] as? [String: Any])?["serverName"] as? String, "de-01.example.com")
        let ws = stream?["wsSettings"] as? [String: Any]
        XCTAssertEqual(ws?["host"] as? String, "de-01.example.com")
        XCTAssertEqual((ws?["headers"] as? [String: Any])?["Host"] as? String, "de-01.example.com")
    }

    func testUsesTheResolverAnswerForNAT64() {
        var config = configuration([trojanOutbound(tag: "straight_de_1", host: "de-01.example.com", ipAddress: "203.0.113.10")])
        let resolver = StubResolver { _ in "64:ff9b::cb00:710a" }

        ServerAddressRewriter(resolver: resolver).apply(to: &config, killSwitchEnabled: true)

        XCTAssertEqual(resolver.asked, [IPv4Address("203.0.113.10")!])
        XCTAssertEqual(server(outbound(config, tag: "straight_de_1"))["address"] as? String, "64:ff9b::cb00:710a")
    }

    /// The backend puts `ip_address` on the bridge and not on the exit server behind it, which the
    /// bridge reaches: the client applies the same rule to every entry.
    func testBridgeIsDialledByAddressAndProxiedKeepsName() {
        var config = configuration([
            trojanOutbound(tag: "proxied_de_1", host: "de-01.example.com", ipAddress: nil, via: "bridge_de_1"),
            trojanOutbound(tag: "bridge_de_1", host: "br-01.example.com", ipAddress: "198.51.100.20"),
        ])

        let count = ServerAddressRewriter(resolver: StubResolver()).apply(to: &config, killSwitchEnabled: true)

        XCTAssertEqual(count, 1)
        XCTAssertEqual(server(outbound(config, tag: "bridge_de_1"))["address"] as? String, "198.51.100.20")
        XCTAssertEqual(server(outbound(config, tag: "proxied_de_1"))["address"] as? String, "de-01.example.com")
    }

    func testInvalidAddressKeepsName() {
        var config = configuration([trojanOutbound(tag: "straight_de_1", host: "de-01.example.com", ipAddress: "not-an-address")])

        let count = ServerAddressRewriter(resolver: StubResolver()).apply(to: &config, killSwitchEnabled: true)

        XCTAssertEqual(count, 0)
        XCTAssertEqual(server(outbound(config, tag: "straight_de_1"))["address"] as? String, "de-01.example.com")
    }

    func testRepeatedApplyGivesTheSameResult() {
        var config = configuration([trojanOutbound(tag: "straight_de_1", host: "de-01.example.com", ipAddress: "203.0.113.10")])
        let rewriter = ServerAddressRewriter(resolver: StubResolver())

        rewriter.apply(to: &config, killSwitchEnabled: true)
        let once = config
        rewriter.apply(to: &config, killSwitchEnabled: true)

        XCTAssertEqual(NSDictionary(dictionary: config), NSDictionary(dictionary: once))
    }

    /// The system resolver answers a literal with the literal itself on an IPv4 network, or with
    /// an IPv6 address on a NAT64 network; never with nothing.
    func testSystemResolverAnswersWithAnAddress() {
        let answer = SystemServerAddressResolver().dialAddress(for: IPv4Address("192.0.2.10")!)

        XCTAssertTrue(IPv4Address(answer) != nil || IPv6Address(answer) != nil, answer)
    }
}
