import NetworkExtension
import os
import VPNService
import CoreLayer

class PacketTunnelProvider: DualityVPNProvider {
    override var resourceBundle: Bundle { Bundle.current }

    override var tunnelSettings: TunnelSettings {
        TunnelSettings(
            outboundsFileURL: GlobalConstants.XTLSLogs.configurationFileURL,
            logConfig: logConfig,
            logger: Logger(
                subsystem: GlobalConstants.tunnelProviderBundle,
                category: "app"
            ),
            ispConfig: .default,
            errorHandler: GlobalHelper.sendMessageToMainApp(message:)
        )
    }

    override func startTunnel(options: [String : NSObject]? = nil) async throws {
        try FileManager().createDirectory(at: GlobalConstants.XTLSLogs.xtlsURL, withIntermediateDirectories: true)
        try await super.startTunnel(options: options)
    }
}


