import CoreLayer
import CoreFoundation

struct GlobalHelper {
    static func sendMessageToMainApp(message: TargetMessage) {
        GlobalUserDefaults.tunnelProviderErrorStorage.wrappedValue = message
        CFNotificationCenter.sendMessage(using: GlobalConstants.targetsNotificationName)
    }
    
}

