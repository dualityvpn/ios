import Foundation
import CoreLayer



protocol ProfileServiceProtocol: AnyObject {
    func getProfile() async throws -> UserProfile
    func getLimits() async throws -> NetworkLimits
    func changeEmail(newEmail: String) async throws
    func changePassword(newPassword: String, currentPassword: String, repeatPassword: String) async throws
    func deleteAccount() async throws
    func updateDevice(token: String) async throws
    func acceptPolicy() async throws
}

final class ProfileService: ProfileServiceProtocol {
    
    private let networkManager: NetworkManager
    
    private enum Constants {
        static var profileURL: URL { defaultEndpoint.wrappedValue.version(.v1).appending(path: "profile") }
        static var changeEmail: URL { defaultEndpoint.wrappedValue.version(.v1).appending(path: "profile/settings/email") }
        static var changePassword: URL { defaultEndpoint.wrappedValue.version(.v1).appending(path: "profile/settings/password") }
        static var device: URL { defaultEndpoint.wrappedValue.version(.v1).appending(path: "profile/device") }
        static var limits: URL { defaultEndpoint.wrappedValue.version(.v1).appending(path: "profile/limits") }
        static var acceptPolicy: URL { defaultEndpoint.wrappedValue.version(.v1).appending(path: "profile/acceptPolicy") }
    }
    
    init(networkManager: NetworkManager) {
        self.networkManager = networkManager
    }

    
    func getProfile() async throws -> UserProfile {
        return try await networkManager.executeRequest(
            url: Constants.profileURL.absoluteString,
            method: .get,
            encoder: .urlEncodedForm,
            
        )
    }
    
    func getLimits() async throws -> NetworkLimits {
        return try await networkManager.executeRequest(url: Constants.limits.absoluteString, method: .get, encoder: .urlEncodedForm)
    }
    
    func changeEmail(newEmail: String) async throws {
        let requestModel = ChangeEmailRequestModel(email: newEmail)
        
        try await networkManager.executeRequest(
            url: Constants.changeEmail.absoluteString,
            method: .patch,
            parameters: requestModel,
            encoder: .json
        )
    }
    
    func changePassword(newPassword: String, currentPassword: String, repeatPassword: String) async throws {
        let requestModel = ChangePasswordRequestModel(currentPassword: currentPassword, newPassword: newPassword, confirmPassword: newPassword)
        
        try await networkManager.executeRequest(
            url: Constants.changePassword.absoluteString,
            method: .patch,
            parameters: requestModel,
            encoder: .json
        )
    }
    
    func updateDevice(token: String) async throws {
        let model = DeviceTokenModel(
            platform: "apple",
            deviceId: token
        )

        try await networkManager.executeRequest(
            url: Constants.device.absoluteString,
            method: .post,
            parameters: model,
            encoder: .json
        )
    }

    func deleteAccount() async throws {
        let requestModel = EmptyRequest()

        try await networkManager.executeRequest(
            url: Constants.profileURL.absoluteString,
            method: .delete,
            parameters: requestModel,
            encoder: .urlEncodedForm
        )
    }

    func acceptPolicy() async throws {
        let requestModel = AcceptPolicyModel(
            isAcceptedTos: true,
            isAcceptedPrivacyPolicy: true,
            isBandwidthAccepted: true
        )

        try await networkManager.executeRequest(
            url: Constants.acceptPolicy.absoluteString,
            method: .post,
            parameters: requestModel,
            encoder: .json
        )
    }
}



struct ChangeEmailRequestModel: Codable {
    let email: String
}

struct ChangePasswordRequestModel: Codable {
    private enum CodingKeys: String, CodingKey {
        case currentPassword = "current_password"
        case newPassword = "new_password"
        case confirmPassword = "confirm_password"
    }
    
    let currentPassword: String
    let newPassword: String
    let confirmPassword: String
}
