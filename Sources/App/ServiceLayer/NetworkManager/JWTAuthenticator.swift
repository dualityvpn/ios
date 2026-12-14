import Foundation
import Alamofire

enum JWTAuthenticatorError: Error {
    case refreshTokenNotFound
    case cannotRetrieveNewToken
    case refreshTokenProblem(Error)
    case networkError
}

class JWTAuthenticator: Authenticator {
    typealias Credential = JWTResponseModel
    
    private enum Constants {
        static var refreshTokenURL: URL { defaultEndpoint.wrappedValue.version(.v1).appending(path: "auth/refresh") }
    }
    private let keychain = KeychainWrapper()
    
    func apply(_ credential: Credential, to urlRequest: inout URLRequest) {
        if urlRequest.url == Constants.refreshTokenURL {
        } else {
            urlRequest.setValue("Bearer " + (credential.accessToken ?? "EMPTY"), forHTTPHeaderField: "Authorization")

            // Add client info headers
            let clientInfo = ServicesDI.shared.clientInfoService
            urlRequest.setValue(clientInfo.versionWithBuild, forHTTPHeaderField: "X-Duality-Client-Version")
            urlRequest.setValue(clientInfo.fingerprint, forHTTPHeaderField: "X-Duality-Client-Fingerprint")
        }
    }
    
    func refresh(_ credential: Credential, for session: Session, completion: @escaping (Result<Credential, Error>) -> Void) {
        guard let jwtModel = keychain.jwtModel else {
            completion(.failure(JWTAuthenticatorError.refreshTokenNotFound))
            return
        }
        
        Task {
            let httpHeaders = HTTPHeaders([.init(name: "Authorization", value: "Bearer " + jwtModel.refreshToken)])
            let response = await ServicesDI.shared.nonAuthNetworkManager.session.request(
                Constants.refreshTokenURL,
                method: .post,
                parameters: EmptyRequest(),
                encoder: .json,
                headers: httpHeaders
            )
                .validate()
                .serializingDecodable(OneResponseModel<JWTResponseModel>.self)
                .response
            
            if let error = response.error, error.responseCode != 401 {
                completion(.failure(JWTAuthenticatorError.refreshTokenProblem(error)))
                return
            } 
            if let value = response.value?.data {
                keychain.jwtModel = value
                completion(.success(value))
            } else {
                NotificationCenter.default.post(
                    name: NetworkNotificationNames.unathorizedMessage,
                    object: nil
                )
                completion(.failure(JWTAuthenticatorError.cannotRetrieveNewToken))
            }
        }
    }
    
    func didRequest(_ urlRequest: URLRequest, with response: HTTPURLResponse, failDueToAuthenticationError error: Error) -> Bool {
        response.statusCode == 401 && (urlRequest.url != Constants.refreshTokenURL)
    }
    
    func isRequest(_ urlRequest: URLRequest, authenticatedWith credential: Credential) -> Bool {
        guard let authorizationHeader = urlRequest.value(forHTTPHeaderField: "Authorization") else { return false }
        return authorizationHeader == "Bearer \(credential.accessToken!)"
    }
}
