import Alamofire
import Foundation
import CoreLayer

enum VPNConfigurationServiceError: Error {
    case wrongOutboundsSetttings
}

final class VPNConfigurationService {
    private let networkManager: NetworkManager
    
    private enum Constants {
        static var availabilityURL: URL { defaultEndpoint.wrappedValue.version(.v2).appending(path: "vpn/availability") }
        static func configURL(_ version: VPNConfigurationVersion) -> URL {
            defaultEndpoint.wrappedValue.version(version.apiVersion).appending(path: "vpn/config")
        }
    }
    
    init(networkManager: NetworkManager) {
        self.networkManager = networkManager
    }
    
    func getServerConfig(
        _ server: RemoteVPNServer,
        routing: UserRoutingModel?,
        version: VPNConfigurationVersion
    ) async throws -> ConfigWithOutbound {
        let groupConfig = GroupConfig(groupID: server.id, routing: routing?.routing)
        
        let data = try await networkManager.executeData(
            url: Constants.configURL(version).absoluteString,
            method: .post,
            parameters: groupConfig,
            encoder: .json
        )

        guard let dictionaryData = convertToDictionary(data: data),
              let outboudsString = dictionaryData["data"] else {
            logNonFatal("Failed to convert data to dictionary for server config", info: ["bytes": String(data.count)])
            throw VPNConfigurationServiceError.wrongOutboundsSetttings
        }
    
        do {
            let outboundsData = try JSONSerialization.data(withJSONObject: outboudsString)
            guard let string = String(data: outboundsData, encoding: .utf8) else {
                logNonFatal("Failed to convert outbounds data to string", info: ["bytes": String(outboundsData.count)])
                throw VPNConfigurationServiceError.wrongOutboundsSetttings
            }
            
            let removedSquareBrackets = removeOuterSquareBrackets(from: string)
            
            guard let data = removedSquareBrackets.data(using: .utf8) else {
                logNonFatal("Failed to encode string after removing square brackets", info: ["length": String(removedSquareBrackets.count)])
                throw VPNConfigurationServiceError.wrongOutboundsSetttings
            }
            
            let dataDictionary = dictionaryData["data"] as?
                [String: Any]
            
            return (ConfigWithOutbound(outboundSettings: data, configId: dataDictionary?["config_id"] as? String))
        } catch {
            logNonFatal("error decoding server config JSON", info: ["error": String(describing: Swift.type(of: error)), "bytes": String(data.count)])
            throw error
        }
    }
    
    func removeOuterSquareBrackets(from string: String) -> String {
        if string.hasPrefix("[") && string.hasSuffix("]") {
            let startIndex = string.index(after: string.startIndex)
            let endIndex = string.index(before: string.endIndex)
            return String(string[startIndex..<endIndex])
        }
        return string
    }
}

func convertToDictionary(data: Data) -> [String: Any]? {
    do {
        return try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any]
    } catch {
        logNonFatal("error converting data to Dictionary", info: ["bytes": String(data.count)])
    }
    return nil
}
