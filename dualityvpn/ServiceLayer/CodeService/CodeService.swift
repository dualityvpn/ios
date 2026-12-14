//
//  CodeService.swift
//  DualityVPN
//

import Foundation

protocol CodeServiceProtocol: AnyObject {
    /// Sends the code as typed to `POST /v1/code/redeem`.
    /// Throws `CodeRedeemError` for a refusal the user can act on, the network error otherwise.
    func redeem(_ code: String) async throws -> RedeemedCode
}

final class CodeService: CodeServiceProtocol {

    private let networkManager: NetworkManager

    private enum Constants {
        static var redeem: URL { defaultEndpoint.wrappedValue.version(.v1).appending(path: "code/redeem") }
    }

    init(networkManager: NetworkManager) {
        self.networkManager = networkManager
    }

    func redeem(_ code: String) async throws -> RedeemedCode {
        do {
            let response: RedeemCodeResponse = try await networkManager.executeRequest(
                url: Constants.redeem.absoluteString,
                method: .post,
                parameters: RedeemCodeRequest(code: code),
                encoder: .json
            )
            return response.redeemed
        } catch {
            throw CodeRedeemError(error) ?? error
        }
    }
}
