import XCTest
@testable import VPNService

/// `BuiltInDNSRewriter`: with the kill switch on, Xray gets its own DNS and the freedom outbounds
/// resolve with it; everything else in the configuration stays as the backend sent it.
final class BuiltInDNSRewriterTests: XCTestCase {

    /// The shape of the backend's v3 configuration: a direct-routed host, a Bypass geoip rule,
    /// a balancer over a Trojan server, `direct_out` and `blackhole`.
    private func configuration(dns: [String: Any]? = nil, directSettings: [String: Any] = [:]) -> [String: Any] {
        var configuration: [String: Any] = [
            "config_id": "example",
            "outbounds": [
                [
                    "protocol": "trojan",
                    "tag": "straight_de_1",
                    "settings": ["servers": [["address": "203.0.113.10", "port": 443, "password": "example"]]],
                ],
                ["protocol": "freedom", "tag": "direct_out", "settings": directSettings],
                ["protocol": "blackhole", "tag": "blackhole", "settings": [:]],
            ],
            "routing": [
                "domainMatcher": "hybrid",
                "domainStrategy": "IPOnDemand",
                "rules": [
                    ["type": "field", "domain": ["domain:api.example.com"], "network": "tcp,udp", "outboundTag": "direct_out"],
                    ["protocol": ["bittorrent"], "outboundTag": "blackhole"],
                    ["type": "field", "ip": ["geoip:ru"], "network": "tcp,udp", "outboundTag": "direct_out"],
                    ["balancerTag": "main_balancer", "network": "tcp,udp"],
                ],
                "balancers": [["tag": "main_balancer", "selector": ["straight_"], "fallbackTag": "blackhole"]],
            ],
        ]
        if let dns { configuration["dns"] = dns }
        return configuration
    }

    private func outbound(_ configuration: [String: Any], tag: String) -> [String: Any] {
        let outbounds = configuration["outbounds"] as? [[String: Any]] ?? []
        return outbounds.first { $0["tag"] as? String == tag } ?? [:]
    }

    private func settings(_ outbound: [String: Any]) -> [String: Any] {
        outbound["settings"] as? [String: Any] ?? [:]
    }

    func testKillSwitchOffLeavesTheConfigurationUntouched() throws {
        let original = configuration()
        var config = original

        let count = try BuiltInDNSRewriter().apply(to: &config, killSwitchEnabled: false)

        XCTAssertEqual(count, 0)
        XCTAssertNil(config["dns"])
        XCTAssertEqual(NSDictionary(dictionary: config), NSDictionary(dictionary: original))
    }

    func testKillSwitchOnAddsTheDNSSectionAndForcesTheDirectOutboundOntoIt() throws {
        let original = configuration()
        var config = original

        let count = try BuiltInDNSRewriter().apply(to: &config, killSwitchEnabled: true)

        XCTAssertEqual(count, 1)
        let dns = config["dns"] as? [String: Any]
        XCTAssertEqual(dns?["servers"] as? [[String: AnyHashable]], [
            ["address": "https+local://1.1.1.1/dns-query", "timeoutMs": 2000],
            ["address": "https+local://8.8.8.8/dns-query", "timeoutMs": 2000],
        ])
        XCTAssertEqual(dns?["queryStrategy"] as? String, "UseIPv4")
        XCTAssertEqual(settings(outbound(config, tag: "direct_out"))["domainStrategy"] as? String, "ForceIPv4")

        // Everything else is as the backend sent it.
        var rest = config
        rest["dns"] = nil
        var outbounds = rest["outbounds"] as? [[String: Any]] ?? []
        outbounds[1]["settings"] = [String: Any]()
        rest["outbounds"] = outbounds
        XCTAssertEqual(NSDictionary(dictionary: rest), NSDictionary(dictionary: original))
    }

    /// A `dns` section from the backend keeps its other keys (static `hosts`), but its servers
    /// are replaced: `localhost` would be the system resolver again.
    func testExistingDNSSectionKeepsHostsAndGetsTheBuiltInServers() throws {
        var config = configuration(dns: [
            "servers": ["localhost", "8.8.4.4"],
            "queryStrategy": "UseIP",
            "hosts": ["api.example.com": "198.51.100.7"],
        ])

        try BuiltInDNSRewriter().apply(to: &config, killSwitchEnabled: true)

        let dns = config["dns"] as? [String: Any]
        let addresses = (dns?["servers"] as? [[String: Any]])?.compactMap { $0["address"] as? String }
        XCTAssertEqual(addresses, ["https+local://1.1.1.1/dns-query", "https+local://8.8.8.8/dns-query"])
        XCTAssertEqual(dns?["queryStrategy"] as? String, "UseIPv4")
        XCTAssertEqual(dns?["hosts"] as? [String: String], ["api.example.com": "198.51.100.7"])
    }

    /// Xray reads `targetStrategy` before `domainStrategy`: one sent by the backend is removed so
    /// the forced strategy is the one used. Other freedom settings are kept.
    func testTargetStrategyIsReplacedAndOtherSettingsKept() throws {
        var config = configuration(directSettings: ["targetStrategy": "UseIP", "fragment": ["packets": "tlshello"]])

        try BuiltInDNSRewriter().apply(to: &config, killSwitchEnabled: true)

        let direct = settings(outbound(config, tag: "direct_out"))
        XCTAssertNil(direct["targetStrategy"])
        XCTAssertEqual(direct["domainStrategy"] as? String, "ForceIPv4")
        XCTAssertEqual(direct["fragment"] as? [String: String], ["packets": "tlshello"])
    }

    func testRepeatedApplyGivesTheSameResult() throws {
        var config = configuration()
        let rewriter = BuiltInDNSRewriter()

        try rewriter.apply(to: &config, killSwitchEnabled: true)
        let once = config
        try rewriter.apply(to: &config, killSwitchEnabled: true)

        XCTAssertEqual(NSDictionary(dictionary: config), NSDictionary(dictionary: once))
    }
}
