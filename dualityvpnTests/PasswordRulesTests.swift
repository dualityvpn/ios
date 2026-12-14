@testable import Duality_VPN
import Foundation
import Quick
import Nimble
import Alamofire

class PasswordRulesSpec: QuickSpec {
    override class func spec() {
        describe("New password field") {
            func passwordError(_ password: String) -> String? {
                let field = OneFieldViewModel(placeholder: "", isSecured: true, type: .password)
                field.textValidation(text: password)
                return field.error
            }

            it("rejects fewer than 8 characters") {
                expect(passwordError("abc1234")).to(equal(TextValidationError.passwordLowPrivacy.description))
            }

            it("accepts 8 characters without digits or special characters") {
                expect(passwordError("abcdefgh")).to(beNil())
            }

            it("accepts exactly 72 bytes") {
                expect(passwordError(String(repeating: "a", count: 72))).to(beNil())
            }

            it("rejects more than 72 bytes") {
                expect(passwordError(String(repeating: "a", count: 73))).to(equal(TextValidationError.passwordTooLong.description))
                expect(passwordError(String(repeating: "я", count: 37))).to(equal(TextValidationError.passwordTooLong.description))
            }
        }

        describe("Email normalization") {
            it("trims and lowercases") {
                expect("  User@Example.COM \n".normalizedEmail).to(equal("user@example.com"))
            }

            it("accepts an email with surrounding spaces") {
                expect(" user@example.com ".isEmail).to(beTrue())
            }
        }

        describe("Reset password email") {
            it("does not check the format") {
                MainActor.assumeIsolated {
                    let keychain = KeychainMock()
                    let repository = AuthorizationRepository(
                        authorizationService: AuthorizationService(networkManager: .init()),
                        profileService: ProfileService(networkManager: .init()),
                        keychain: keychain,
                        biometricService: BiometricServiceMock(),
                        authenticationinterceptor: AuthenticationInterceptor<JWTAuthenticator>(authenticator: .init()),
                        appStorage: DualityAppStorage(),
                        subscriptionService: ServicesDI.shared.subscriptionService,
                        firstLaunchConfigurator: FirstLaunchConfigurator(keychainWrapper: keychain)
                    )
                    let viewModel = RecoverAccountViewModel(authorizationRepository: repository)
                    viewModel.emailViewModel.textValidation(text: "not-an-email")
                    expect(viewModel.emailViewModel.error).to(beNil())
                    expect(viewModel.isResetButtonDisabled).to(beFalse())
                    expect(viewModel.emailViewModel.getContentType()).to(equal(.username))
                }
            }
        }

        describe("Change email current password") {
            it("only has to be entered") {
                MainActor.assumeIsolated {
                    let viewModel = ChangeEmailViewModel(profileService: ProfileService(networkManager: .init()))
                    viewModel.emailPasswordConfirmationViewModel.textValidation(text: "abc")
                    expect(viewModel.emailPasswordConfirmationViewModel.error).to(beNil())
                }
            }
        }

        describe("API error body") {
            it("decodes the detail when the error meta is an object") {
                let body = """
                {"meta":null,"errors":[{"code":40003,"title":"ApplicationError","id":null,"detail":"Password must be at least 8 characters","meta":{"errors":[{"type":"password_too_short","loc":["password"],"msg":"Password must be at least 8 characters"}]}}]}
                """
                let response = try? JSONDecoder().decode(OneResponseModel<EmptyRequest>.self, from: Data(body.utf8))
                expect(response?.errors?.first?.detail).to(equal("Password must be at least 8 characters"))
                expect(response?.errors?.first?.localizedDescription).to(equal("Password must be at least 8 characters"))
            }
        }
    }
}
