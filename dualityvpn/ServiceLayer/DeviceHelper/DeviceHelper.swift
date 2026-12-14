import Network
import CoreTelephony

#if os(iOS)
import UIKit
#else
import AppKit
#endif

func collectConnectionDebugInfo(completion: @escaping ([String: String]) -> Void) {
    let monitor = NWPathMonitor()
    let queue = DispatchQueue(label: "ConnectionDebugMonitor")
    
    monitor.pathUpdateHandler = { path in
        var info: [String: String] = [:]
        
        if path.status == .satisfied {
            if path.usesInterfaceType(.wifi) {
                info["connectionType"] = "Wi-Fi"
            } else if path.usesInterfaceType(.cellular) {
                #if os(iOS)
                info["connectionType"] = "Cellular"
                let telephony = CTTelephonyNetworkInfo()
                if let radio = telephony.serviceCurrentRadioAccessTechnology?.values.first {
                    info["radioType"] = radio
                }
                #endif
            }
        } else {
            info["connectionType"] = "No connection"
        }
        
#if os(iOS)
        info["deviceModel"] = UIDevice.current.model
        info["systemVersion"] = UIDevice.current.systemVersion
#else
        let osVersion = ProcessInfo.processInfo.operatingSystemVersion
        let versionString = "\(osVersion.majorVersion).\(osVersion.minorVersion).\(osVersion.patchVersion)"
        info["deviceModel"] = macHardwareModel()
        info["systemVersion"] = versionString
#endif
        monitor.cancel()
        completion(info)
    }
    
    monitor.start(queue: queue)
}

#if os(macOS)
/// The hardware model ("Mac14,2"), never the computer's name: the name usually holds the owner's name
private func macHardwareModel() -> String {
    var size = 0
    sysctlbyname("hw.model", nil, &size, nil, 0)
    guard size > 0 else { return "Mac" }
    var model = [CChar](repeating: 0, count: size)
    guard sysctlbyname("hw.model", &model, &size, nil, 0) == 0 else { return "Mac" }
    return String(cString: model)
}
#endif
