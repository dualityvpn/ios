import Foundation
import UserNotifications

protocol NotificationServiceProtocol {
    func sendLocalPush(message: String, delay: TimeInterval)
    func sendError(error: Error)
}

final class NotificationService: NotificationServiceProtocol {
    func sendError(error: Error) {
        sendLocalPush(message: error.localizedDescription, delay: 0.1)
    }
    
    func sendLocalPush(message: String, delay: TimeInterval) {
        sendLocalPush(title: Loc.Notification.title, message: message, delay: delay)
    }
    
    
    private func sendLocalPush(title: String, message: String, delay: TimeInterval) {
        let center = UNUserNotificationCenter.current()
        
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = message
        content.sound = UNNotificationSound.default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: delay , repeats: false)
        
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        
        center.add(request) { (error) in
            if let error = error {
                print("Error adding notification: \(error)")
                logNonFatal("fail send local push", info: ["error": error.localizedDescription])
            } else {
                print("Notification sent.")
            }
        }
    }
}
