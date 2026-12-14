import Foundation
import Alamofire

struct ErrorModel: Error, Codable {
    let code: Int
    let title: String
    let id: String?
    let detail: String?
}

struct OneResponseModel<T: Codable>: Codable {
    let errors: [ErrorModel]?
    let data: T?
}

struct JWTResponseModel: Codable {
    private enum CodingKeys : String, CodingKey {
        case accessToken = "access_token"
        case refreshToken = "refresh_token"
    }

    var accessToken: String?
    let refreshToken: String
}

extension JWTResponseModel: AuthenticationCredential {
    var requiresRefresh: Bool { false }
}

extension ErrorModel: CustomStringConvertible, LocalizedError {
    var description: String { detail ?? "Unknown error" }
    
    var localizedDescription: String { detail ?? "Unknown error" }
    
    var errorDescription: String? { detail ?? "Unknown error" }
}
