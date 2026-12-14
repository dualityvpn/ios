import Foundation

protocol NetworkMockable {
    static var networkMock: Self { get }
}


extension Array: NetworkMockable where Element == RemoteVPNServer {
    static var networkMock: Array<Element> {
        [PreviewModels.remoteVPNServer]
    }
}

extension JWTResponseModel: NetworkMockable {
    static var networkMock: JWTResponseModel { .init(accessToken: "accessToken", refreshToken: "refresh") }
}

extension UserProfile: NetworkMockable {
    static var networkMock: UserProfile {
        UserProfile(
            userID: "1",
            type: .developer,
            email: "developer@example.com",
            isVerified: true,
            subscription: .init(isPremium: true, isLifetime: true, accessLevel: .premium, activeUntil: .init())
        )
    }
}

extension NetworkLimits: NetworkMockable {
    static var networkMock: NetworkLimits {
        NetworkLimits(
            limits: .init(
                currentUsage: 123123,
                maxUsage: 10000000,
                nextReset: Date(timeIntervalSinceNow: 60*60*24)
            ),
            isOnline: true,
            isSuspended: false
        )
    }
}
