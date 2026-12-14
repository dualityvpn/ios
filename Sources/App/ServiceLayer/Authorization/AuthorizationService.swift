import Foundation
import CoreLayer

enum NetworkManagerError: Error {
    case responseIsEmpty
    case noReply
}

/// @mockable
protocol AuthorizationServiceProtocol {
    func signUp(
        using username: String,
        password: String,
        email: String,
        firstName: String,
        lastName: String,
        deviceToken: DeviceTokenModel,
        referralCode: String?,
        referrerUserId: String?
    ) async throws -> JWTResponseModel
    func signIn(
        using username: String,
        password: String
    ) async throws -> JWTResponseModel
    func signInWithFirebase(
        idToken: String,
        fingerprint: String,
        referralCode: String?,
        referrerUserId: String?
    ) async throws -> JWTResponseModel
    func recover(using email: String) async throws
}

final class AuthorizationService: AuthorizationServiceProtocol {
    private let networkManager: NetworkManager
    
    private enum Constants {
        static var signUpURL: URL { defaultEndpoint.wrappedValue.version(.v1).appending(path: "auth/signUp") }
        static var signInURL: URL { defaultEndpoint.wrappedValue.version(.v1).appending(path: "auth/login") }
        static var firebaseLoginURL: URL { defaultEndpoint.wrappedValue.version(.v1).appending(path: "auth/login/firebase") }
        static var restore: URL { defaultEndpoint.wrappedValue.version(.v1).appending(path: "auth/restore") }
    }
    
    init(networkManager: NetworkManager) {
        self.networkManager = networkManager
    }
    
    func signUp(
        using username: String,
        password: String,
        email: String,
        firstName: String,
        lastName: String,
        deviceToken: DeviceTokenModel,
        referralCode: String? = nil,
        referrerUserId: String? = nil
    ) async throws -> JWTResponseModel {
        let requestModel = SignUpModel(
            username: username,
            password: password,
            email: email,
            firstName: firstName,
            lastName: lastName,
            device: deviceToken,
            referralCode: referralCode,
            referrerUserId: referrerUserId
        )

        return try await networkManager.executeRequest(
            url: Constants.signUpURL.absoluteString,
            method: .post,
            parameters: requestModel,
            encoder: .json
        )
    }
    
    func signIn(
        using username: String,
        password: String
    ) async throws -> JWTResponseModel {
        let requestModel = SignInModel(username: username, password: password)
        
        return try await networkManager.executeRequest(
            url: Constants.signInURL.absoluteString,
            method: .post,
            parameters: requestModel,
            encoder: .urlEncodedForm
        )
    }
    
    func signInWithFirebase(
        idToken: String,
        fingerprint: String,
        referralCode: String? = nil,
        referrerUserId: String? = nil
    ) async throws -> JWTResponseModel {
        let requestModel = FirebaseLoginModel(
            idToken: idToken,
            fingerprint: fingerprint,
            referralCode: referralCode,
            referrerUserId: referrerUserId
        )

        return try await networkManager.executeRequest(
            url: Constants.firebaseLoginURL.absoluteString,
            method: .post,
            parameters: requestModel,
            encoder: .json
        )
    }
    
    func recover(using email: String) async throws {
        let requestModel = RecoverAccountRequestModel(email: email)
        
        try await networkManager.executeRequest(
            url: Constants.restore.absoluteString,
            method: .post,
            parameters: requestModel,
            encoder: .json
        )
    }
}

