import Foundation

enum UserType: String, Codable {
    case customer
    case developer
}

struct UserProfile: Codable, Equatable {
    struct Subscription: Codable, Equatable {
        private enum CodingKeys : String, CodingKey {
            case isPremium = "is_premium"
            case activeUntil = "active_until"
            case isLifetime = "is_lifetime"
            case accessLevel = "access_level_id"
        }
        
        enum AccessLevel: String, Codable, Equatable {
            case basic
            case premium
        }
        
        // This property is now showing if user has any status
        let isPremium: Bool
        let isLifetime: Bool
        let accessLevel: AccessLevel?
        let activeUntil: Date?
    }
    
    let userID: String
    let type: UserType
    let email: String
    let isVerified: Bool
    let subscription: Subscription
    
    private enum CodingKeys : String, CodingKey {
        case isVerified = "is_verified"
        case email = "email"
        case subscription = "status"
        case userID = "user_id"
        case type
    }
}

extension UserProfile {
    var isDeveloper: Bool {
        type == .developer
    }
}
