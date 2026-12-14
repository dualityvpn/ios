//
//  ConnectivityHostsService.swift
//  dualityvpn
//

import Foundation
import CoreLayer
import Alamofire

final class ConnectivityHostsService {
    private let networkManager: NetworkManager
    private let decryptor: Decryptor
    private let secrets: Result<ConfigDecryptionSecrets, Error>

    init(
        networkManager: NetworkManager,
        decryptor: Decryptor,
        secrets: Result<ConfigDecryptionSecrets, Error>
    ) {
        self.networkManager = networkManager
        self.decryptor = decryptor
        self.secrets = secrets
    }

    func requestNewConfiguration() {
        
        Task {
            do {
                let configuration = try await fetchConfiguration()
                
                AppConfig.stored = configuration
            } catch let error as EnvironmentFileError {
                print("Cannot fetch new configuration: \(error)")
                logNonFatal("Config decryption secrets are not available", info: ["error": "\(error)"])
            } catch {
                print("Cannot fetch new configuration: \(error)")
            }
        }
    }

    private func fetchConfiguration() async throws -> AppConfig {
        let secrets = try secrets.get()

        let encryptedData = try await networkManager.executeData(
            url: AppConfig.stored.connectionConfigURL.absoluteString,
            method: .get,
            encoder: URLEncodedFormParameterEncoder.default,
            cache: .doNotCache
        )

        guard let encryptedBase64String = String(data: encryptedData, encoding: .utf8) else {
            throw DecryptorError.decodingFailed
        }

        guard let data = Data(base64Encoded: encryptedBase64String.trimmingCharacters(in: .whitespacesAndNewlines)) else {
            throw DecryptorError.dataCorrupted
        }

        let decryptedData = try decryptor.decryptAES256CBCBase64(
            data,
            password: secrets.password,
            saltbase64: secrets.saltBase64,
            ivBase64: secrets.ivBase64
        )

        return try JSONDecoder().decode(AppConfig.self, from: decryptedData)
    }
}
