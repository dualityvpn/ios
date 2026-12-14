import Foundation
import CoreLayer

#warning("notificationCallbak success config string log is not really working")
func notificationCallback(
    center: CFNotificationCenter?,
    observer: UnsafeMutableRawPointer?,
    name: CFNotificationName?,
    object: UnsafeRawPointer?,
    userInfo: CFDictionary?
) {
    if let message = GlobalUserDefaults.tunnelProviderErrorStorage.wrappedValue {
        DispatchQueue.main.async {
            ServicesDI.shared.innerNotificationHandler.handleExtensionMessage(message: message)
        }
    } else {
        print("Empty tunnelProviderErrorStorage.")
    }
    GlobalUserDefaults.tunnelProviderErrorStorage.wrappedValue = nil
}

final class InnerNotificationHandler: AppConfiguratorProtocol {
    func configure() {
        registerForCallbacks()
    }
    
    func handleExtensionMessage(message: TargetMessage) {
        switch message.status {
        case .success(let successMessage):
            print("Non-fatal operation success: \(successMessage)")
        case .error(let title, let errorMessage):
            let errorTitle = title ?? "Error"
            logNonFatal(errorTitle, info: ["message": errorMessage])
        }
    }
    
    private func registerForCallbacks() {
        let notificationName = GlobalConstants.targetsNotificationName as CFString
        CFNotificationCenterAddObserver(
            CFNotificationCenterGetDarwinNotifyCenter(),
            nil,
            notificationCallback,
            notificationName,
            nil,
            .deliverImmediately
        )
    }
}
