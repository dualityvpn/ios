@testable import Duality_VPN
import Quick
import Nimble
import Foundation

/// Answers every request of its session with one canned HTTP response and keeps the request
final class CodeRedeemURLProtocolStub: URLProtocol {
    static var statusCode = 200
    static var body = Data()
    static var lastRequest: URLRequest?
    static var lastBody: Data?

    static func answer(_ statusCode: Int, _ json: String) {
        self.statusCode = statusCode
        body = Data(json.utf8)
        lastRequest = nil
        lastBody = nil
    }

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        Self.lastRequest = request
        Self.lastBody = request.httpBody ?? request.httpBodyStream.map(Self.read)
        let response = HTTPURLResponse(
            url: request.url!,
            statusCode: Self.statusCode,
            httpVersion: "HTTP/1.1",
            headerFields: ["Content-Type": "application/json"]
        )!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Self.body)
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}

    private static func read(_ stream: InputStream) -> Data {
        stream.open()
        defer { stream.close() }
        var data = Data()
        var buffer = [UInt8](repeating: 0, count: 1024)
        while stream.hasBytesAvailable {
            let count = stream.read(&buffer, maxLength: buffer.count)
            guard count > 0 else { break }
            data.append(buffer, count: count)
        }
        return data
    }
}

final class CodeServiceMock: CodeServiceProtocol {
    var result: Result<RedeemedCode, Error> = .success(.referral(.networkMock))
    private(set) var redeemedCodes = [String]()

    func redeem(_ code: String) async throws -> RedeemedCode {
        redeemedCodes.append(code)
        return try result.get()
    }
}

final class CodeRepositoryMock: CodeRepositoryProtocol {
    var result: Result<RedeemedCode, Error> = .success(.referral(.networkMock))
    private(set) var redeemedCodes = [String]()

    func redeem(_ code: String) async throws -> RedeemedCode {
        redeemedCodes.append(code)
        return try result.get()
    }
}

final class ProfileRepositoryMock: ProfileRepositoryProtocol {
    @Published var profile: UserProfile?
    @Published var networkLimits: NetworkLimits?
    var profilePublisher: Published<UserProfile?>.Publisher { $profile }
    var networkLimitsPublisher: Published<NetworkLimits?>.Publisher { $networkLimits }

    private(set) var profileUpdates = 0
    private(set) var limitsUpdates = 0

    func updateProfile() async throws { profileUpdates += 1 }
    func updateLimits() async throws { limitsUpdates += 1 }
    func deleteAccount() async throws {}
}

final class SubscriptionProfileRefresherMock: SubscriptionProfileRefresherProtocol {
    var error: Error?
    private(set) var refreshes = 0

    func refreshProfile() async throws {
        refreshes += 1
        if let error { throw error }
    }
}

private let voucherAnswer = """
{"data": {"redeemed": {"kind": "voucher", "product_id": "premium_yearly", "access_level": "premium",
"period_months": 12, "access_until": "2027-12-08T10:00:00Z"}}, "meta": null}
"""

private let referralAnswer = """
{"data": {"redeemed": {"kind": "referral", "success": true, "referrer_package_id": "SMALL",
"referred_package_id": "SMALL", "referrer_id": null}}, "meta": null}
"""

private func refusalAnswer(_ code: Int) -> String {
    """
    {"errors": [{"code": \(code), "title": "Refused", "id": null, "detail": "refused", "meta": null}], "meta": null}
    """
}

private let accessUntil = Date(timeIntervalSince1970: 1_828_260_000) // 2027-12-08T10:00:00Z

class CodeServiceSpec: AsyncSpec {
    override class func spec() {
        describe("CodeService") {
            var service: CodeService!

            beforeEach {
                let configuration = URLSessionConfiguration.ephemeral
                configuration.protocolClasses = [CodeRedeemURLProtocolStub.self]
                service = CodeService(networkManager: NetworkManager(configuration: configuration))
            }

            func redeemError(_ code: String = "ABCD") async -> Error? {
                do {
                    _ = try await service.redeem(code)
                    return nil
                } catch {
                    return error
                }
            }

            it("posts the code as typed to /v1/code/redeem") {
                CodeRedeemURLProtocolStub.answer(200, referralAnswer)

                _ = try await service.redeem("abcd-EFGH 2345-6789")

                let request = CodeRedeemURLProtocolStub.lastRequest
                expect(request?.httpMethod).to(equal("POST"))
                expect(request?.url?.path).to(endWith("/v1/code/redeem"))
                let body = try JSONDecoder().decode(
                    [String: String].self,
                    from: CodeRedeemURLProtocolStub.lastBody ?? Data()
                )
                expect(body).to(equal(["code": "abcd-EFGH 2345-6789"]))
            }

            it("answers a voucher with its plan and access_until") {
                CodeRedeemURLProtocolStub.answer(200, voucherAnswer)

                let redeemed = try await service.redeem("ABCD")

                expect(redeemed).to(equal(.voucher(VoucherRedeemed(
                    productId: "premium_yearly",
                    accessLevel: "premium",
                    periodMonths: 12,
                    accessUntil: accessUntil
                ))))
            }

            it("reads access_until with fractional seconds too") {
                CodeRedeemURLProtocolStub.answer(
                    200,
                    voucherAnswer.replacingOccurrences(of: "10:00:00Z", with: "10:00:00.250000Z")
                )

                let redeemed = try await service.redeem("ABCD")

                guard case .voucher(let voucher) = redeemed else { return fail("not a voucher") }
                expect(voucher.accessUntil.timeIntervalSince1970).to(beCloseTo(1_828_260_000.25, within: 0.001))
            }

            it("answers a referral or promo code") {
                CodeRedeemURLProtocolStub.answer(200, referralAnswer)

                let redeemed = try await service.redeem("FRIEND")

                expect(redeemed).to(equal(.referral(ApplyReferralCodeResponse(
                    success: true,
                    referrerPackageId: "SMALL",
                    referredPackageId: "SMALL",
                    referrerId: nil
                ))))
            }

            let refusals: [(status: Int, code: Int, error: CodeRedeemError)] = [
                (404, 15001, .notFound),
                (409, 15002, .alreadyRedeemed),
                (409, 15004, .unavailable),
                (409, 15008, .activeSubscription),
                (400, 13201, .notFound),
                (400, 13202, .notFound),
                (400, 13203, .ownCode),
                (400, 13204, .expired),
                (400, 13205, .alreadyUsed),
                (400, 13206, .alreadyUsed),
                (400, 13301, .unlimitedTraffic)
            ]
            for refusal in refusals {
                it("turns \(refusal.code) into \(refusal.error)") {
                    CodeRedeemURLProtocolStub.answer(refusal.status, refusalAnswer(refusal.code))

                    let error = await redeemError()

                    expect(error as? CodeRedeemError).to(equal(refusal.error))
                }
            }

            it("turns 429 into too many attempts") {
                CodeRedeemURLProtocolStub.answer(429, #"{"detail": "Rate limit exceeded. Try again in 3600 seconds."}"#)

                let error = await redeemError()

                expect(error as? CodeRedeemError).to(equal(.tooManyAttempts))
            }

            it("passes on a refusal it does not know") {
                CodeRedeemURLProtocolStub.answer(503, refusalAnswer(99999))

                let error = await redeemError()

                expect(error).toNot(beNil())
                expect(error as? CodeRedeemError).to(beNil())
            }
        }
    }
}

class CodeRepositorySpec: AsyncSpec {
    override class func spec() {
        describe("CodeRepository") {
            var service: CodeServiceMock!
            var profileRepository: ProfileRepositoryMock!
            var refresher: SubscriptionProfileRefresherMock!
            var repository: CodeRepository!

            beforeEach {
                service = CodeServiceMock()
                profileRepository = ProfileRepositoryMock()
                refresher = SubscriptionProfileRefresherMock()
                repository = CodeRepository(
                    codeService: service,
                    profileRepository: profileRepository,
                    subscriptionRefresher: refresher
                )
            }

            it("refreshes the Adapty and the backend profile after a redemption") {
                service.result = .success(.voucher(VoucherRedeemed(
                    productId: "premium_yearly", accessLevel: "premium", periodMonths: 12, accessUntil: accessUntil
                )))

                _ = try await repository.redeem("ABCD")

                expect(service.redeemedCodes).to(equal(["ABCD"]))
                expect(refresher.refreshes).to(equal(1))
                expect(profileRepository.profileUpdates).to(equal(1))
                expect(profileRepository.limitsUpdates).to(equal(1))
            }

            it("keeps the redemption when the Adapty profile cannot be refreshed") {
                refresher.error = NetworkError.timeout

                let redeemed = try await repository.redeem("FRIEND")

                expect(redeemed).to(equal(.referral(.networkMock)))
                expect(profileRepository.profileUpdates).to(equal(1))
            }

            it("refreshes nothing after a refusal") {
                service.result = .failure(CodeRedeemError.activeSubscription)

                await expect { try await repository.redeem("ABCD") }.to(throwError(CodeRedeemError.activeSubscription))
                expect(refresher.refreshes).to(equal(0))
                expect(profileRepository.profileUpdates).to(equal(0))
            }
        }
    }
}

class EnterCodeViewModelSpec: AsyncSpec {
    override class func spec() {
        describe("EnterCodeViewModel") {
            var repository: CodeRepositoryMock!
            var viewModel: EnterCodeViewModel!

            beforeEach { @MainActor in
                repository = CodeRepositoryMock()
                viewModel = EnterCodeViewModel(codeRepository: repository, locale: Locale(identifier: "en_US"))
            }

            @MainActor func type(_ text: String) {
                viewModel.codeViewModel.textValidation(text: text)
            }

            it("keeps Redeem disabled for a blank code") { @MainActor in
                type("   ")

                expect(viewModel.isRedeemDisabled).to(beTrue())
                await viewModel.redeem()
                expect(repository.redeemedCodes).to(beEmpty())
            }

            it("sends the code without the spaces around it") { @MainActor in
                type("  abcd-efgh  ")
                expect(viewModel.isRedeemDisabled).to(beFalse())

                await viewModel.redeem()

                expect(repository.redeemedCodes).to(equal(["abcd-efgh"]))
            }

            it("shows the plan and the date of a redeemed voucher") { @MainActor in
                repository.result = .success(.voucher(VoucherRedeemed(
                    productId: "premium_yearly", accessLevel: "premium", periodMonths: 12, accessUntil: accessUntil
                )))
                type("ABCD")

                await viewModel.redeem()

                expect(viewModel.isShowingResult).to(beTrue())
                expect(viewModel.resultMessage).to(equal(Loc.Code.Voucher.redeemed(Loc.Common.premium, "December 8, 2027")))
                expect(viewModel.isLoading).to(beFalse())
            }

            it("shows that a referral code was applied") { @MainActor in
                type("FRIEND")

                await viewModel.redeem()

                expect(viewModel.resultMessage).to(equal(Loc.Code.Referral.applied))
            }

            it("explains that a key can be redeemed once the subscription ends") { @MainActor in
                repository.result = .failure(CodeRedeemError.activeSubscription)
                type("ABCD")

                await viewModel.redeem()

                expect(viewModel.isShowingResult).to(beFalse())
                expect(viewModel.codeViewModel.error).to(equal(Loc.Code.Error.activeSubscription))
                expect(viewModel.isRedeemDisabled).to(beFalse())
            }

            it("asks to try later after too many attempts") { @MainActor in
                repository.result = .failure(CodeRedeemError.tooManyAttempts)
                type("ABCD")

                await viewModel.redeem()

                expect(viewModel.codeViewModel.error).to(equal(Loc.Code.Error.tooManyAttempts))
            }

            it("shows the network error for any other failure") { @MainActor in
                repository.result = .failure(NetworkError.noInternet)
                type("ABCD")

                await viewModel.redeem()

                expect(viewModel.codeViewModel.error).to(equal(Loc.NetworkError.noInternet))
            }
        }
    }
}
