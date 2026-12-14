import NetworkExtension
import Network
import CoreLayer
import OSLog
import CoreFoundation
import Logger

public enum PacketTunnelProviderError: Error {
    case shouldBeStartedFromApp
    case configFileNotExists
    case configFileIsCorrupted
    case failedWriteNewConfig
    case failedCreateLogFile
    case failedReadOutboundsConfig
    case logConfigFileNotExists
    case xtlsError(String)
    case socks5Tunnel(String)
}

open class DualityVPNProvider: NEPacketTunnelProvider {
    enum Constants {
        static let socksPort = 10800
        static let MTU = 8500
    }

    // MARK: Restart settle tunables

    /// Upper bound on how long a restart waits for xray to report itself down before
    /// starting the new instance. Bounded so a restart can never spin.
    private static let settleTimeoutMs = 2_000
    /// Initial poll interval when waiting for xray to go down.
    private static let settleInitialPollMs: UInt64 = 25
    /// Cap on the poll interval (backoff never exceeds this).
    private static let settleMaxPollMs: UInt64 = 200
    /// Fixed grace after xray is down for the SOCKS listener (which has no status
    /// probe) to release its port before we rebind it.
    private static let settleSocksGraceMs = 150

    /// Tunables for the WiFi<->cellular fast-reconnect network-change handling.
    /// Kept as a thin alias over ``NetworkChangeDecider/Config`` so the guard values live in
    /// exactly one
    /// place (the pure decider) while preserving the constant names used here.
    enum NetSwitch {
        private static let defaults = NetworkChangeDecider.Config()
        /// Collapse the burst of NWPath callbacks a handover emits into a single restart.
        static let debounceSeconds: TimeInterval = defaults.debounceSeconds
        /// Anti-loop safety valve: if more than `rateCapMaxRestarts` restarts happen
        /// within `rateCapWindowSeconds`, back off for `rateCapCooldownSeconds`.
        static let rateCapMaxRestarts = defaults.rateCapMaxRestarts
        static let rateCapWindowSeconds: TimeInterval = defaults.rateCapWindowSeconds
        static let rateCapCooldownSeconds: TimeInterval = defaults.rateCapCooldownSeconds
    }

    open var resourceBundle: Bundle { Bundle.main }
    open var tunnelSettings: TunnelSettings { fatalError() }

    private let xtlsRunner = XTLSRunner()
    let queue = DispatchQueue(label: "duality.vpn.io")

    private var tun2SocksRunner: Tun2SocksRunner?

    /// Captured once when the tunnel starts so restarts reuse the exact same config
    /// (the `tunnelSettings` computed property builds a fresh instance on each access).
    private var activeTunnelSettings: TunnelSettings?

    // MARK: Network-change handling (WiFi <-> cellular fast reconnect)

    /// Dedicated os.Logger category so the owner can grep "netswitch" in Console.app.
    /// Uses the tunnel-provider extension's own bundle identifier as the subsystem
    /// (matches `GlobalConstants.tunnelProviderBundle` at runtime in the NE process),
    /// so `DualityVPNProvider` stays free of any app-target dependency.
    private lazy var netLog = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "DualityPacketTunnelProvider",
        category: "netswitch"
    )

    private var pathMonitor: Network.NWPathMonitor?
    /// Serial queue for all network-change bookkeeping and restart orchestration.
    private let networkChangeQueue = DispatchQueue(label: "duality.vpn.netswitch")

    /// Pure decision logic (signature diff, first-update swallow, debounce, rate-cap).
    /// Only touched on `networkChangeQueue`. Uses the wall clock, same as the old inline
    /// `Date()` calls.
    private let decider = NetworkChangeDecider(clock: { Date() })

    /// Phase 2: binds every xray-dialed socket to the active interface (IP_BOUND_IF), so
    /// after a handover new connections egress over the live interface. No-ops gracefully
    /// if the framework lacks the dialer-controller symbol (see XraySocketBinder).
    private lazy var socketBinder = XraySocketBinder { [weak self] message in
        self?.netLog.log("\(message, privacy: .public)")
    }

    /// Pending debounced restart; cancelled/replaced by newer path updates.
    private var pendingNetworkChangeWorkItem: DispatchWorkItem?
    /// Serialization guard: true while a stop->start restart is in flight. This is
    /// framework-coupled (paired with `reasserting`) so it stays in the adapter.
    private var isApplyingNetworkChange = false

    open override func startTunnel(options: [String: NSObject]? = nil) async throws {
        tunnelSettings.logger.debug("Starting tunnel with options")

        let settings = tunnelSettings
        activeTunnelSettings = settings

        try await setupTunnelNetworkSettings(settings)
        try await startStack(settings: settings)

        // Start observing network path changes only after the stack is up.
        startPathMonitor()
    }

    open override func stopTunnel(with reason: NEProviderStopReason) async {
        await super.stopTunnel(with: reason)

        // Cancel the monitor + any pending restart first, so nothing races a restart
        // after we've torn down.
        stopPathMonitor()

        stopStack()
        activeTunnelSettings = nil
    }

    // MARK: - Stack lifecycle (reused by start + restart, DRY)

    /// Starts xray + tun2socks. Reused by `startTunnel` and by `restartStack`.
    private func startStack(settings: TunnelSettings) async throws {
        // With the kill switch the system drops this process's DNS queries for its own
        // connections: the servers are dialled by address (see ServerAddressRewriter). Read on
        // every (re)start, so the NAT64 synthesis follows the current network.
        let configurationLoader = ConfigurationLoader(
            packetFlow: packetFlow,
            tunnelSettings: settings,
            killSwitchEnabled: protocolConfiguration.includeAllNetworks
        )
        let configuration = try configurationLoader.buildXtlsConfiguration(inboundPort: Constants.socksPort)

        let runner = Tun2SocksRunner(logger: settings.logger, errorHandler: settings.errorHandler)
        tun2SocksRunner = runner

        // Phase 2: register the socket-bind controller before xray starts dialing, so
        // every outbound socket is pinned to the active interface. Registration is
        // process-wide and idempotent across restarts.
        socketBinder.registerIfAvailable()

        try await xtlsRunner.start(configuration: configuration, tunnelSettings: settings)
        try await runner.start(mtu: Constants.MTU, port: Constants.socksPort)
    }

    /// Stops tun2socks + xray. This immediately kills stale sockets bound to a dead
    /// interface (no TCP-timeout wait) — the whole point of the fast reconnect.
    private func stopStack() {
        tun2SocksRunner?.stop()
        tun2SocksRunner = nil
        xtlsRunner.stop()
    }

    /// Hard stop -> re-apply tunnel settings -> hard start. Runs off the serial
    /// networkChangeQueue via `handleNetworkChange`. Logs Δt for on-device measurement.
    private func restartStack() async {
        guard let settings = activeTunnelSettings else {
            netLog.error("netswitch: restartStack aborted — no active tunnel settings")
            return
        }

        reasserting = true
        let startTime = DispatchTime.now()

        stopStack()

        // Stop is not guaranteed to be synchronous: `LibXrayStopXray()` and
        // `Socks5Tunnel.quit()` tear down asynchronously. Restarting immediately can
        // hit "xray already running" / SOCKS port (10800) already-in-use. Wait — bounded
        // — until xray actually reports itself down before starting again.
        await settleUntilStackDown()

        let stoppedTime = DispatchTime.now()
        let stopMs = Double(stoppedTime.uptimeNanoseconds - startTime.uptimeNanoseconds) / 1_000_000.0
        netLog.log("netpath: stack stopped (Δt \(stopMs, format: .fixed(precision: 1)) ms)")

        do {
            // Re-apply setTunnelNetworkSettings so the TUN
            // is re-provided and tun2socks can re-grab the fd.
            try await setupTunnelNetworkSettings(settings)
            try await startStack(settings: settings)

            let restartedTime = DispatchTime.now()
            let totalMs = Double(restartedTime.uptimeNanoseconds - startTime.uptimeNanoseconds) / 1_000_000.0
            netLog.log("netpath: stack restarted (total Δt \(totalMs, format: .fixed(precision: 1)) ms)")
        } catch {
            // First start failed — most likely the previous instance hadn't fully
            // released the SOCKS port / xray state yet. Tear back down, settle once
            // more, and make exactly ONE bounded retry before giving up. Never spin.
            netLog.error("netpath: stack restart failed (\(String(describing: error), privacy: .public)) — retrying once after settle")
            stopStack()
            await settleUntilStackDown()

            do {
                try await setupTunnelNetworkSettings(settings)
                try await startStack(settings: settings)

                let restartedTime = DispatchTime.now()
                let totalMs = Double(restartedTime.uptimeNanoseconds - startTime.uptimeNanoseconds) / 1_000_000.0
                netLog.log("netpath: stack restarted on retry (total Δt \(totalMs, format: .fixed(precision: 1)) ms)")
            } catch {
                netLog.error("netpath: stack restart FAILED after retry — \(String(describing: error), privacy: .public)")
            }
        }

        reasserting = false
    }

    /// Bounded wait for the xray core to report itself down after `stopStack()`.
    ///
    /// Polls `XTLSRunner.isRunning` (backed by `LibXrayGetXrayState`) with a short
    /// backoff up to `Self.settleTimeoutMs`. This is strictly bounded — it can never
    /// spin: it returns as soon as xray is down, or after the cap elapses. tun2socks
    /// has no equivalent status API, so once xray is down we give the SOCKS listener a
    /// tiny fixed grace to release its port before we rebind it.
    private func settleUntilStackDown() async {
        let deadline = DispatchTime.now().uptimeNanoseconds + UInt64(Self.settleTimeoutMs) * 1_000_000
        var pollMs: UInt64 = Self.settleInitialPollMs

        while xtlsRunner.isRunning, DispatchTime.now().uptimeNanoseconds < deadline {
            try? await Task.sleep(nanoseconds: pollMs * 1_000_000)
            // Exponential-ish backoff, capped, so we poll cheaply but stay responsive.
            pollMs = min(pollMs * 2, Self.settleMaxPollMs)
        }

        if xtlsRunner.isRunning {
            netLog.warning("netpath: xray still reports running after \(Self.settleTimeoutMs)ms settle cap — proceeding anyway")
        }

        // hev-socks5 has no status probe; give the SOCKS listener a brief fixed grace
        // to release the port before the new instance rebinds it.
        try? await Task.sleep(nanoseconds: UInt64(Self.settleSocksGraceMs) * 1_000_000)
    }

    // MARK: - Network path monitoring

    private func startPathMonitor() {
        stopPathMonitor()

        decider.reset()

        let monitor = Network.NWPathMonitor()
        monitor.pathUpdateHandler = { [weak self] path in
            self?.handlePathUpdate(path)
        }
        pathMonitor = monitor
        monitor.start(queue: networkChangeQueue)
        netLog.log("netpath: monitor started")
    }

    private func stopPathMonitor() {
        pathMonitor?.cancel()
        pathMonitor = nil
        // Cancel any pending restart so no restart fires after stop.
        pendingNetworkChangeWorkItem?.cancel()
        pendingNetworkChangeWorkItem = nil
    }

    /// Runs on `networkChangeQueue`.
    private func handlePathUpdate(_ path: Network.NWPath) {
        // Keep the socket-bind interface index fresh on every path update, so sockets
        // dialed after a restart bind to the new (e.g. cellular) interface.
        socketBinder.updateActiveInterfaceIndex(for: path)

        let signature = pathSignature(for: path)
        let previousSignature = decider.lastSignature
        let hadPrevious = previousSignature != nil

        let decision = decider.onPathUpdate(signature)

        // Swallow the very first update so startup doesn't trigger a restart.
        if !hadPrevious, !decision.meaningful {
            netLog.log("netpath: initial path \(String(describing: signature), privacy: .public)")
            return
        }

        guard decision.meaningful else { return }

        netLog.log("netpath: change detected \(String(describing: previousSignature), privacy: .public) -> \(String(describing: signature), privacy: .public)")

        // Coalesce path changes that arrive mid-restart.
        if isApplyingNetworkChange || reasserting {
            netLog.debug("netpath: ignoring change while restart in progress")
            return
        }

        scheduleNetworkChangeHandling()
    }

    /// Debounce the change with a cancellable work item so a burst of NWPath
    /// callbacks (e.g. unsatisfied->satisfied blip during a handover) collapses
    /// into a single restart after the path settles.
    private func scheduleNetworkChangeHandling() {
        pendingNetworkChangeWorkItem?.cancel()

        let workItem = DispatchWorkItem { [weak self] in
            guard let self else { return }
            self.pendingNetworkChangeWorkItem = nil

            if self.isApplyingNetworkChange || self.reasserting {
                self.netLog.debug("netpath: skipping — restart already in progress")
                return
            }

            // Rate-cap / cooldown safety valve — delegated to the pure decider.
            guard self.decider.onDebounceElapsed() else {
                self.netLog.warning("netpath: rate-cap backoff — skipping restart (cooldown/limit)")
                return
            }

            self.isApplyingNetworkChange = true
            self.netLog.log("netpath: debounced, restarting")

            Task { [weak self] in
                guard let self else { return }
                await self.restartStack()
                self.networkChangeQueue.async {
                    self.isApplyingNetworkChange = false
                }
            }
        }

        pendingNetworkChangeWorkItem = workItem
        networkChangeQueue.asyncAfter(deadline: .now() + NetSwitch.debounceSeconds, execute: workItem)
    }

    /// Maps an `NWPath` into a framework-free ``NetworkChangeDecider/PathSignature`` for
    /// the pure decider. React only when this changes meaningfully. Interfaces are ranked
    /// by preference (wired>wifi>cellular) so a healthy WiFi isn't abandoned for cellular
    /// unnecessarily. The `interfaces` string folds in the same `usesInterfaceType` and
    /// ranked-interface data the old string signature encoded, so the meaningful-change
    /// semantics are byte-for-byte equivalent.
    private func pathSignature(for path: Network.NWPath) -> NetworkChangeDecider.PathSignature {
        // Sort by preference (wired>wifi>cellular>other) then by index for stability.
        let ranked = path.availableInterfaces
            .sorted { lhs, rhs in
                let lr = Self.interfaceRank(lhs.type)
                let rr = Self.interfaceRank(rhs.type)
                if lr != rr { return lr < rr }
                return lhs.index < rhs.index
            }
            .map { "\($0.type):\($0.index)" }

        // Preserve every discriminating field from the previous string signature so no
        // meaningful change is lost or newly introduced.
        let interfaces = "wired=\(path.usesInterfaceType(.wiredEthernet)) "
            + "wifi=\(path.usesInterfaceType(.wifi)) "
            + "cell=\(path.usesInterfaceType(.cellular)) "
            + "ifaces=[\(ranked.joined(separator: ","))]"

        // Best transport in use, by preference, for the decider's transportRank.
        let rank: NetworkChangeDecider.TransportRank
        if path.usesInterfaceType(.wiredEthernet) {
            rank = .wired
        } else if path.usesInterfaceType(.wifi) {
            rank = .wifi
        } else if path.usesInterfaceType(.cellular) {
            rank = .cellular
        } else if path.status == .satisfied {
            rank = .other
        } else {
            rank = .none
        }

        return NetworkChangeDecider.PathSignature(
            status: "\(path.status)",
            transportRank: rank,
            interfaces: interfaces,
            expensive: path.isExpensive,
            constrained: path.isConstrained
        )
    }

    private static func interfaceRank(_ type: Network.NWInterface.InterfaceType) -> Int {
        switch type {
        case .wiredEthernet: return 0
        case .wifi: return 1
        case .cellular: return 2
        case .loopback: return 3
        case .other: return 4
        @unknown default: return 5
        }
    }

    // MARK: Setup Functions

    private func setupTunnelNetworkSettings(_ settings: TunnelSettings) async throws {
        let netSettings = try createTunnelSettings(settings)
        try await setTunnelNetworkSettings(netSettings)
    }

    // MARK: Helper Functions

    private func createTunnelSettings(_ settings: TunnelSettings) throws -> NEPacketTunnelNetworkSettings {
        let ipv4 = NEIPv4Settings(addresses: [settings.ispConfig.ipv4Address], subnetMasks: [settings.ispConfig.ipv4SubnetMask])
        ipv4.includedRoutes = [NEIPv4Route.default()]

        // All IPv6 goes into the tunnel too, so it cannot leave through the physical interface
        // next to the tunnel. Without `ipv6Settings` the system routes no IPv6 to the TUN.
        let ipv6 = NEIPv6Settings(
            addresses: [settings.ispConfig.ipv6Address],
            networkPrefixLengths: [settings.ispConfig.ipv6NetworkPrefixLength]
        )
        ipv6.includedRoutes = [NEIPv6Route.default()]

        let dns = NEDNSSettings(servers: settings.ispConfig.dnsServers)
        dns.matchDomains = [""]

        let netSettings = NEPacketTunnelNetworkSettings(tunnelRemoteAddress: settings.ispConfig.tunnelRemoteAddress)
        netSettings.ipv4Settings = ipv4
        netSettings.ipv6Settings = ipv6
        netSettings.mtu = NSNumber(value: Constants.MTU)
        netSettings.dnsSettings = dns

        return netSettings
    }
}

extension Network.NWPath.Status: @retroactive CustomStringConvertible {
    public var description: String {
        switch self {
        case .satisfied: return "satisfied"
        case .unsatisfied: return "unsatisfied"
        case .requiresConnection: return "requiresConnection"
        @unknown default: return "unknown"
        }
    }
}

func nonFatalError(message: String, info: [String:String] = [:]) {
    AssertionLogger.shared.log(message,level: .info,  domain: "Tunnel Provider", info: info)
}
