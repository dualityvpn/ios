import Foundation

enum KeychainNetworkConstants {
    static let userDataKey = "user_data"
    static let userBiometricDataKey = "user_biometric_data"
}

enum NetworkNotificationNames {
    static let unathorizedMessage = Notification.Name("unathorizedMessage")
}
