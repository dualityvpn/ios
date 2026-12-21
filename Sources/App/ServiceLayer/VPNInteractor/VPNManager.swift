import Foundation
import NetworkExtension
import Combine
import CoreLayer

struct ConfigWithOutbound: Codable {
    let outboundSettings: Data
    let configId: String?
}

extension NEVPNStatus: CustomStringConvertible {
    public var description: String {
        switch self {
        case .disconnected: return "Disconnected"
        case .invalid: return "Invalid"
        case .connected: return "Connected"
        case .connecting: return "Connecting"
        case .disconnecting: return "Disconnecting"
        case .reasserting: return "Reasserting"
        }
    }
}

enum VPNManagerError: Error {
    case fileWritingDenied
    case explicitlyCancelled
    case failedDueToConfigurationError
}

extension VPNManagerError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .fileWritingDenied:
            return Loc.VPNError.fileWritingDenied
        case .explicitlyCancelled:
            return Loc.VPNError.explicitlyCancelled
        case .failedDueToConfigurationError:
            return Loc.VPNError.configurationVerificationFailed
        }
    }
}

public class VPNManager: VPNService {
    var connectionStatusPublisher: AnyPublisher<ConnectionStatus, Never> { $status.eraseToAnyPublisher() }
    var connectionStatus: ConnectionStatus { status }
    
    @Published private var status: ConnectionStatus = .disconnected
    public var manager = NEVPNManager.shared()
    
    public init() {
        Task { @MainActor in
            try await loadVPNPreference(shouldCreateEmpty: false)
            checkNEStatus(nestatus: manager.connection.status)
        }
        
        NotificationCenter.default.addObserver(
            forName: NSNotification.Name.NEVPNStatusDidChange,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            guard let nevpnconn = notification.object as? NEVPNConnection else {
                logNonFatal("not gett NEVPNConnection")
                return
            }
            
            self?.checkNEStatus(nestatus: nevpnconn.status)
        }
    }
    
    
    func connect(config: ConfigWithOutbound, fromShortCut: Bool = false) async throws {
        try await loadVPNPreference(shouldCreateEmpty: true)  // Load preferences first
        try await toggleVPNConnection(outbounds: config.outboundSettings)  // Then attempt to connect
    }
    
    func disconnect() async throws {
        stop()
    }

    /// Saves the kill switch setting on the tunnel configuration and, when the tunnel is up,
    /// reconnects it: the system reads `includeAllNetworks` only when the tunnel starts.
    func applyKillSwitchSetting() async throws {
        let wasActive = Self.isActive(manager.connection.status)
        try await loadVPNPreference(shouldCreateEmpty: false)
        guard wasActive else { return }

        stop()
        await waitUntilTunnelDown()
        try manager.connection.startVPNTunnel()
    }

    /// The kill switch is `includeAllNetworks`: while the tunnel is on, the system sends all
    /// traffic into it and drops what cannot go through it, also when the tunnel drops.
    /// Local network devices (printers, AirPlay) stay reachable. `excludeAPNs` and
    /// `excludeCellularServices` keep their system default (`true`).
    static func applyKillSwitch(_ isEnabled: Bool, to configuration: NEVPNProtocol) {
        configuration.includeAllNetworks = isEnabled
        configuration.excludeLocalNetworks = true
    }
    
    private func loadVPNPreference(shouldCreateEmpty: Bool) async throws {
        let managers = try await NETunnelProviderManager.loadAllFromPreferences()
        
        if managers.isEmpty {
            guard shouldCreateEmpty else { return }
            let newManager = NETunnelProviderManager()
            let protocolConfiguration = NETunnelProviderProtocol()
            protocolConfiguration.serverAddress = "DualityServer"  // Placeholder server address
            protocolConfiguration.providerBundleIdentifier = GlobalConstants.tunnelProviderBundle // Required
            
            newManager.protocolConfiguration = protocolConfiguration
            newManager.localizedDescription = "Duality.Socks"
            self.manager = newManager
        } else {
            self.manager = managers.first!
        }
        
        manager.isEnabled = true
        if let configuration = manager.protocolConfiguration {
            Self.applyKillSwitch(GlobalUserDefaults.killSwitchEnabled.wrappedValue, to: configuration)
        }
        try await manager.saveToPreferences()  // Ensure preferences are saved
        try await manager.loadFromPreferences()  // Load them back for consistency
    }
    
    private func toggleVPNConnection(outbounds: Data) async throws {
        try outbounds.write(to: GlobalConstants.XTLSLogs.configurationFileURL)
        // A tunnel stopped right before (a connect with another configuration) starts once it is down
        if manager.connection.status == .disconnecting {
            await waitUntilTunnelDown()
        }
        if self.manager.connection.status == .disconnected || self.manager.connection.status == .invalid {
            try self.manager.connection.startVPNTunnel()
        }
    }
    
    private func stop() {
        self.manager.connection.stopVPNTunnel()
    }

    private static func isActive(_ status: NEVPNStatus) -> Bool {
        switch status {
        case .connected, .connecting, .reasserting:
            return true
        case .disconnected, .disconnecting, .invalid:
            return false
        @unknown default:
            return false
        }
    }

    /// Bounded wait (10 s) for the system to report the tunnel down before it is started again.
    private func waitUntilTunnelDown() async {
        let pollNanoseconds: UInt64 = 100_000_000
        for _ in 0..<100 {
            let status = manager.connection.status
            if status == .disconnected || status == .invalid { return }
            try? await Task.sleep(nanoseconds: pollNanoseconds)
        }
    }
    
    @objc
    func checkNEStatus(nestatus: NEVPNStatus) {
        switch nestatus {
        case .disconnected:
            status = .disconnected
        case .connecting:
            status = .connecting
        case .connected:
            status = .connected(.init(connectedDate: manager.connection.connectedDate ?? Date()))
        case .reasserting:
            status = .disconnected
        case .disconnecting:
            status = .disconnected
        case .invalid:
            status = .disconnected
        @unknown default:
            status = .disconnected
        }
    }
}

