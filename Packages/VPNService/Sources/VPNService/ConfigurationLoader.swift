import Foundation
import CoreLayer
import NetworkExtension
import os

final class ConfigurationLoader {
    let packetFlow: NEPacketTunnelFlow
    let tunnelSettings: TunnelSettingsProtocol?
    /// `includeAllNetworks` of the running tunnel: the servers are then dialled by address and
    /// Xray resolves the names of its direct connections with its own DNS.
    private let killSwitchEnabled: Bool
    private let serverAddressRewriter: ServerAddressRewriter
    private let builtInDNSRewriter: BuiltInDNSRewriter

    init(
        packetFlow: NEPacketTunnelFlow,
        tunnelSettings: TunnelSettingsProtocol?,
        killSwitchEnabled: Bool,
        serverAddressRewriter: ServerAddressRewriter = ServerAddressRewriter(),
        builtInDNSRewriter: BuiltInDNSRewriter = BuiltInDNSRewriter()
    ) {
        self.packetFlow = packetFlow
        self.tunnelSettings = tunnelSettings
        self.killSwitchEnabled = killSwitchEnabled
        self.serverAddressRewriter = serverAddressRewriter
        self.builtInDNSRewriter = builtInDNSRewriter
    }
    
    func buildXtlsConfiguration(inboundPort: Int) throws -> String {
        var configuration = try loadV2Configuration()
        guard let tunnelSettings = tunnelSettings else {
            nonFatalError(message: "Empty tunnel settings")
            throw PacketTunnelProviderError.failedReadOutboundsConfig
        }
        
        let dialledByAddress = serverAddressRewriter.apply(to: &configuration, killSwitchEnabled: killSwitchEnabled)
        let resolvedByBuiltInDNS = try builtInDNSRewriter.apply(to: &configuration, killSwitchEnabled: killSwitchEnabled)
        if killSwitchEnabled {
            tunnelSettings.logger.log("kill switch on: \(dialledByAddress, privacy: .public) server(s) dialled by address, \(resolvedByBuiltInDNS, privacy: .public) direct outbound(s) resolved by Xray's own DNS")
        }
        configuration["log"] = try tunnelSettings.logConfig?.toDictionary() ?? [:]
        configuration["inbounds"] = [
            try InboundsConfig.socksConfig(port: inboundPort).toDictionary(),
            try InboundsConfig.httpConfig(port: 8080).toDictionary()
        ]
        
        let jsonData = try JSONSerialization.data(withJSONObject: configuration, options: [])
        
        guard let jsonString = String(data: jsonData, encoding: .utf8) else {
            nonFatalError(message: "empty json data in leaf configuration")
            throw PacketTunnelProviderError.failedReadOutboundsConfig
        }
        
        tunnelSettings.errorHandler?(.init(
            status: .success(message: jsonString)
        ))
        return jsonString
    }
    
    private func loadV2Configuration() throws -> [String: Any] {
        guard let tunnelSettings = tunnelSettings else {
            nonFatalError(message: "Empty tunnel settings")
            throw PacketTunnelProviderError.failedReadOutboundsConfig
        }
        guard let data = try? Data(contentsOf: tunnelSettings.outboundsFileURL),
              let dictionary = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] else {
            nonFatalError(message: "failed leaf outbounds configuration")
            throw PacketTunnelProviderError.failedReadOutboundsConfig
        }
        
        return dictionary
    }
    
    private func getSocketDescriptor() -> Int32 {
        if #available(iOS 15, *) {
            var buf = [CChar](repeating: 0, count: Int(IFNAMSIZ))
            let utunPrefix = "utun".utf8CString.dropLast()
            return (0...1024).first { (fd: Int32) -> Bool in
                var len = socklen_t(buf.count)
                return getsockopt(fd, 2, 2, &buf, &len) == 0 && buf.starts(with: utunPrefix)
            }!
        } else {
            if let value = self.packetFlow.value(forKeyPath: "socket.fileDescriptor") as? Int32 {
                return value
            } else {
                fatalError("Failed to get socket file descriptor")
            }
        }
    }
}


extension Encodable {
    func toDictionary() throws -> [String: Any] {
        
        // Encode to JSON data
        let data = try JSONEncoder().encode(self)
        // Convert JSON data to dictionary
        if let dictionary = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] {
            return dictionary
        } else {
            throw NSError(domain: "Invalid data", code: 0, userInfo: nil)
        }
    }
}
