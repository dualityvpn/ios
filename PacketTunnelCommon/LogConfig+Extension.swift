import Foundation
import CoreLayer
import VPNService

extension Bundle {
    static var current: Bundle {
        class __ { }
        return Bundle(for: __.self)
    }
}


var logConfig: LogConfig? {
    let isDeveloper = GlobalUserDefaults.userProfileStorage.wrappedValue?.isDeveloper ?? false
    
    switch (BuildConfig.appConfiguration, isDeveloper) {
    case (.appStore, true):
        return LogConfig.default(leveled: .info)
    case (.appStore, false):
        return LogConfig.none
    case (.debug, _):
        return LogConfig.default(leveled: .debug)
    case (.testFlight, true):
        return LogConfig.default(leveled: .info)
    case (.testFlight, false):
        return LogConfig.none
    }
}

extension LogConfig {
    static func `default`(leveled: LogConfig.Level) -> LogConfig {
        .file(
            access: GlobalConstants.XTLSLogs.accessLogURL.path,
            error: GlobalConstants.XTLSLogs.errorLogURL.path,
            level: leveled
        )
    }
}
