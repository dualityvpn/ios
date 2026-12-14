import Foundation
import os
import CoreLayer

public protocol TunnelSettingsProtocol {
    var outboundsFileURL: URL { get }
    var logger: Logger { get }
    var logConfig: LogConfig? { get }
    var ispConfig: ISPTunnelConfig { get }
    var errorHandler: ((TargetMessage) -> ())? { get }
}

public struct TunnelSettings: TunnelSettingsProtocol {
    public let outboundsFileURL: URL
    public let logConfig: LogConfig?
    public let logger: Logger
    public let ispConfig: ISPTunnelConfig
    public var errorHandler: ((CoreLayer.TargetMessage) -> ())?

    public init(
        outboundsFileURL: URL,
        logConfig: LogConfig?,
        logger: Logger,
        ispConfig: ISPTunnelConfig,
        errorHandler: ((TargetMessage) -> ())?
    ) {
        self.outboundsFileURL = outboundsFileURL
        self.logConfig = logConfig
        self.logger = logger
        self.ispConfig = ispConfig
        self.errorHandler = errorHandler
    }
}

public extension TunnelSettingsProtocol {
    /// The file Xray runs from: the configuration of `outboundsFileURL` as the extension completed
    /// it (log, inbounds, server addresses with the kill switch). Kept apart so the app's file stays
    /// as the backend sent it, and a later start without the kill switch dials the names again.
    var xrayConfigurationFileURL: URL {
        outboundsFileURL.deletingLastPathComponent().appendingPathComponent("xray_config.json")
    }
}
