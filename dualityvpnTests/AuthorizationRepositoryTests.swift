@testable import Duality_VPN
import Quick
import Nimble
import Alamofire
import Combine

final class KeychainMock: KeychainWrapperProtocol {
    var dictionaryValues = [String: Codable]()

    func getValue<T: Codable>(for key: String) throws -> T {
        if let value = dictionaryValues[key] {
            return value as! T
        }

        throw KeychainError.empty
    }
    func setValue<T: Codable>(value: T?, for key: String) throws {
        dictionaryValues[key] = value
    }
}

final class BiometricServiceMock: BiometricServiceProtocol {
    var canLogWithBiometrics = false

    func saveCredentials(username: String, password: String) async throws {}
    func changePassword(newPassword: String) async throws {}
    func getCredentials() async throws -> Credentials {
        Credentials(username: "", password: "")
    }
    func removeCredentials() throws {}
    func getImageNameBiometricType() -> String { "" }
}

class AuthorizationRepositorySpec: QuickSpec {
    override class func spec() {
        describe("Authorisation init") {
            var keychain: KeychainWrapperProtocol?
            var repository: AuthorizationRepository!

            func makeRepository(keychain: KeychainWrapperProtocol) -> AuthorizationRepository {
                .init(
                    authorizationService: AuthorizationService(networkManager: .init()),
                    profileService: ProfileService(networkManager: .init()),
                    keychain: keychain,
                    biometricService: BiometricServiceMock(),
                    authenticationinterceptor: AuthenticationInterceptor<JWTAuthenticator>(authenticator: .init()),
                    appStorage: DualityAppStorage(),
                    subscriptionService: ServicesDI.shared.subscriptionService,
                    firstLaunchConfigurator: FirstLaunchConfigurator(keychainWrapper: keychain)
                )
            }

            beforeEach {
                GlobalUserDefaults.ifFirstLaunch.wrappedValue = false
            }

            context("keychain has valid jwtToken") {
                beforeEach {
                    keychain = KeychainMock()
                    keychain?.jwtModel = .init(accessToken: "1234", refreshToken: "1234")
                }

                it("has authorized state") {
                    repository = makeRepository(keychain: keychain!)

                    expect(repository.state).to(equal(.authorized))
                }
            }

            context("keychain has no jwtToken") {
                beforeEach {
                    keychain = KeychainMock()
                }

                it("has authorized state") {
                    repository = makeRepository(keychain: keychain!)

                    expect(repository.state).to(equal(.nonAuthorized))
                }
            }
        }
    }
}
