import Foundation

// MARK: - Build Version (how app is distributed)
public enum BuildVersion: String {
    case debug
    case testFlight
    case appStore
}

// MARK: - Build Config
public struct BuildConfig {
    private static let isTestFlight = Bundle.main.appStoreReceiptURL?.lastPathComponent == "sandboxReceipt"

    public static var isDebug: Bool {
        #if DEBUG
        return true
        #else
        return false
        #endif
    }

    public static let appConfiguration: BuildVersion = {
        if isDebug {
            return .debug
        } else if isTestFlight {
            return .testFlight
        } else {
            return .appStore
        }
    }()
}
