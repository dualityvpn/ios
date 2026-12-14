import Foundation
#if os(iOS)
import UIKit
#else
import AppKit
import IOKit
#endif

final class ClientInfoService {
    let versionWithBuild: String
    let fingerprint: String

    init() {
        let version = Bundle.main.releaseVersionNumber ?? "unknown"
        let build = Bundle.main.buildVersionNumber ?? "unknown"
        self.versionWithBuild = "\(version)+\(build)"
        self.fingerprint = ClientInfoService.generateFingerprint()
    }

    /// Generates fingerprint: base64(deviceId-model)
    private static func generateFingerprint() -> String {
        let deviceId: String
        let model: String

        #if os(iOS)
        deviceId = UIDevice.current.identifierForVendor?.uuidString ?? "unknown"
        model = UIDevice.current.model
        #else
        deviceId = getMacHardwareUUID() ?? "unknown"
        model = Host.current().localizedName ?? "Mac"
        #endif

        let fingerprintString = "\(deviceId)-\(model)"
        return fingerprintString.data(using: .utf8)?.base64EncodedString() ?? "unknown"
    }

    #if os(macOS)
    private static func getMacHardwareUUID() -> String? {
        let matchingDict = IOServiceMatching("IOPlatformExpertDevice")
        let service = IOServiceGetMatchingService(kIOMainPortDefault, matchingDict)
        defer { IOObjectRelease(service) }

        guard let uuidData = IORegistryEntryCreateCFProperty(
            service,
            kIOPlatformUUIDKey as CFString,
            kCFAllocatorDefault,
            0
        )?.takeRetainedValue() as? String else {
            return nil
        }
        return uuidData
    }
    #endif
}
