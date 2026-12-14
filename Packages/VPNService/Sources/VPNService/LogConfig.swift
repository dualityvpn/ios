import Foundation
import CoreLayer

public struct LogConfig: Codable {
    public enum Level: String, Codable {
        case debug
        case info
        case warning
        case error
        case none
    }
    
    public enum MaskLevel: String, Codable {
        case quarter
        case half
        case full
    }
    
    /// File path for access logs. Use "none" to disable access logs.
    public var access: String
    /// File path for error logs. Use "none" to disable error logs.
    public var error: String
    /// The overall log level.
    public var loglevel: Level
    /// Whether DNS logs should be output.
    public var dnsLog: Bool
    /// IP address masking level for privacy protection.
    public var maskAddress: MaskLevel?
    
    public init(
        access: String,
        error: String,
        loglevel: Level,
        dnsLog: Bool = false,
        maskAddress: MaskLevel? = nil
    ) {
        self.access = access
        self.error = error
        self.loglevel = loglevel
        self.dnsLog = dnsLog
        self.maskAddress = maskAddress
    }
    
    public static func file(
        access: String,
        error: String,
        level: Level = .warning,
        dnsLog: Bool = false,
        maskAddress: MaskLevel? = nil
    ) -> LogConfig {
        return LogConfig(
            access: access,
            error: error,
            loglevel: level,
            dnsLog: dnsLog,
            maskAddress: maskAddress
        )
    }
    
    /// Creates a log configuration using the folder of the app group `appGroup`
    public static func groupFolder(
        appGroup: String,
        accessFileName: String = "access.log",
        errorFileName: String = "error.log",
        level: Level = .warning,
        dnsLog: Bool = false,
        maskAddress: MaskLevel? = nil
    ) -> LogConfig {
        let groupURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroup)
        let xtlsURL = groupURL?.appendingPathComponent("xtls")
        
        let accessPath = xtlsURL?.appendingPathComponent(accessFileName).path ?? "/tmp/\(accessFileName)"
        let errorPath = xtlsURL?.appendingPathComponent(errorFileName).path ?? "/tmp/\(errorFileName)"
        
        return LogConfig(
            access: accessPath,
            error: errorPath,
            loglevel: level,
            dnsLog: dnsLog,
            maskAddress: maskAddress
        )
    }
    
    /// Disables all logging
    public static func disabled() -> LogConfig {
        return LogConfig(
            access: "none",
            error: "none",
            loglevel: .none,
            dnsLog: false,
            maskAddress: nil
        )
    }
    
    /// A default configuration (no logging).. Should be empty
    public static var none: LogConfig? { nil }
}
