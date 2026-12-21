@testable import Duality_VPN
import Alamofire
import Foundation
import Quick
import Nimble

class VPNConfigurationVersionPolicySpec: QuickSpec {
    override class func spec() {
        describe("The failure of a connect attempt") {
            func httpError(_ code: Int) -> AFError {
                .responseValidationFailed(reason: .unacceptableStatusCode(code: code))
            }

            func allowsFallback(_ error: Error) -> Bool {
                VPNConnectionFailure(error).allowsFallback
            }

            context("when the configuration request does not get the backend's answer") {
                it("falls back on transport errors") {
                    expect(allowsFallback(NetworkError.timeout)).to(beTrue())
                    expect(allowsFallback(NetworkError.sslError)).to(beTrue())
                    expect(allowsFallback(AFError.sessionTaskFailed(error: URLError(.timedOut)))).to(beTrue())
                    expect(allowsFallback(AFError.sessionTaskFailed(error: URLError(.networkConnectionLost)))).to(beTrue())
                    expect(allowsFallback(URLError(.cannotConnectToHost))).to(beTrue())
                }

                it("falls back on an HTTP error without the backend's error body") {
                    expect(allowsFallback(httpError(403))).to(beTrue())
                    expect(allowsFallback(httpError(404))).to(beTrue())
                    expect(allowsFallback(httpError(502))).to(beTrue())
                }

                it("falls back on a malformed configuration") {
                    expect(allowsFallback(VPNConfigurationServiceError.wrongOutboundsSetttings)).to(beTrue())
                }
            }

            context("when the tunnel does not work") {
                it("falls back when the connection check through the tunnel fails") {
                    expect(allowsFallback(VPNConnectionAttemptError.tunnelNotVerified)).to(beTrue())
                }
            }

            context("when the previous configuration would fail the same way") {
                it("does not fall back on authentication errors") {
                    expect(VPNConnectionFailure(httpError(401))).to(equal(.authentication))
                    let refreshFailure = AFError.requestRetryFailed(
                        retryError: JWTAuthenticatorError.cannotRetrieveNewToken,
                        originalError: AFError.sessionTaskFailed(error: URLError(.userAuthenticationRequired))
                    )
                    expect(VPNConnectionFailure(refreshFailure)).to(equal(.authentication))
                    expect(allowsFallback(refreshFailure)).to(beFalse())
                    expect(allowsFallback(AFError.requestAdaptationFailed(error: AuthenticationError.missingCredential))).to(beFalse())
                }

                it("does not fall back on errors the backend reports") {
                    let limitExceeded = ErrorModel(code: APIErrorCode.trafficLimitExceeded.code, title: "Limit", id: nil, detail: nil)

                    expect(VPNConnectionFailure(limitExceeded)).to(equal(.backend))
                    expect(allowsFallback(limitExceeded)).to(beFalse())
                }

                it("does not fall back without an internet connection") {
                    expect(allowsFallback(NetworkError.noInternet)).to(beFalse())
                    expect(allowsFallback(URLError(.notConnectedToInternet))).to(beFalse())
                }
            }

            context("when the user acted") {
                it("does not fall back on a cancel or on leaving the app") {
                    expect(allowsFallback(VPNManagerError.explicitlyCancelled)).to(beFalse())
                    expect(allowsFallback(CancellationError())).to(beFalse())
                    expect(allowsFallback(AFError.explicitlyCancelled)).to(beFalse())
                    expect(allowsFallback(URLError(.cancelled))).to(beFalse())
                }
            }

            it("does not fall back on other errors") {
                expect(allowsFallback(VPNManagerError.fileWritingDenied)).to(beFalse())
            }
        }

        describe("The configuration version policy") {
            var policy: VPNConfigurationVersionPolicy!

            beforeEach {
                policy = VPNConfigurationVersionPolicy()
            }

            it("starts with the enhanced configuration") {
                expect(policy.firstVersion).to(equal(.enhanced))
            }

            it("offers the previous configuration once after the enhanced one failed") {
                expect(policy.fallbackVersion(after: .tunnelNotWorking, of: .enhanced)).to(equal(.previous))
                expect(policy.fallbackVersion(after: .tunnelNotWorking, of: .previous)).to(beNil())
            }

            it("offers no other configuration for a failure that stands") {
                expect(policy.fallbackVersion(after: .backend, of: .enhanced)).to(beNil())
                expect(policy.fallbackVersion(after: .authentication, of: .enhanced)).to(beNil())
                expect(policy.fallbackVersion(after: .userAction, of: .enhanced)).to(beNil())
            }

            it("starts with the previous configuration once it connected") {
                policy.didConnect(with: .previous)

                expect(policy.firstVersion).to(equal(.previous))
            }

            it("keeps the enhanced configuration while it connects") {
                policy.didConnect(with: .enhanced)

                expect(policy.firstVersion).to(equal(.enhanced))
            }

            it("remembers the choice in memory only") {
                policy.didConnect(with: .previous)

                expect(VPNConfigurationVersionPolicy().firstVersion).to(equal(.enhanced))
            }
        }
    }
}
