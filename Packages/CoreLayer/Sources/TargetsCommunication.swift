import Foundation

extension CFNotificationCenter {
    public static func sendMessage(using notificationName: String) {
        CFNotificationCenterPostNotification(
            CFNotificationCenterGetDarwinNotifyCenter(),
            CFNotificationName(notificationName as CFString),
            nil,
            nil,
            true
        )
    }
}

public struct TargetMessage: Codable {
    public enum `Type`: Codable {
        case success(message: String)
        case error(title: String?, errorMessage: String)
    }
    
    public var status: Type
    
    public init(status: TargetMessage.`Type`) {
        self.status = status
    }
 
}
