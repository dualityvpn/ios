import Foundation

protocol ClientServiceProtocol {
    func getLatestVersion() async throws -> ClientVersion
    func getAvailableFeatures() async throws -> ClientFeatures
    func touch(configId: String?, retry: RetryType) async throws
    /// Where the backend sees the device: country and public address of the request.
    func getConnectionLocation() async throws -> ClientConnectionTouch
    func sendReport(report: ClientReport) async throws
}

enum Platform {
    case iOS
    case macOS

    static var current: String {
        #if os(macOS)
        return "mac"
        #else
        return "ios"
        #endif
    }
}

final class ClientService: ClientServiceProtocol {

    private let networkManager: NetworkManager

    private enum Constants {
        static var version: URL { defaultEndpoint.wrappedValue.version(.v1).appending(path: "client/version") }
        static var features: URL { defaultEndpoint.wrappedValue.version(.v1).appending(path: "client/features") }
        static var touch: URL { AppConfig.stored.touchEndpoint.version(.v1).appending(path: "client/connection/touch") }
        static var report: URL { defaultEndpoint.wrappedValue.version(.v1).appending(path: "client/connection/report") }
    }

    init(networkManage: NetworkManager) {
        self.networkManager = networkManage
    }
    
    func getLatestVersion() async throws -> ClientVersion {
        let platformModel = PlatformRequestModel(platform: Platform.current, configId: nil)
        return try await networkManager.executeRequest(
            url: Constants.version.absoluteString,
            method: .get,
            parameters: platformModel,
            encoder: .urlEncodedForm
        )
    }
    
    func getAvailableFeatures() async throws -> ClientFeatures {
        let platformModel = PlatformRequestModel(platform: Platform.current, configId: nil)
        return try await networkManager.executeRequest(
            url: Constants.features.absoluteString,
            method: .get,
            parameters: platformModel,
            encoder: .urlEncodedForm
        )
    }
    
    func touch(configId: String?, retry: RetryType) async throws {
        let requestModel = PlatformRequestModel(platform: Platform.current, configId: configId)
        try await networkManager.executeRequest(
            url: Constants.touch.absoluteString,
            method: .get,
            parameters: requestModel,
            interceptor: retry.interceptor
        )
    }
    
    func getConnectionLocation() async throws -> ClientConnectionTouch {
        let requestModel = PlatformRequestModel(platform: Platform.current, configId: nil)
        return try await networkManager.executeRequest(
            url: Constants.touch.absoluteString,
            method: .get,
            parameters: requestModel,
            encoder: .urlEncodedForm
        )
    }

    func sendReport(report: ClientReport) async throws {
        try await networkManager.executeRequest(
            url: Constants.report.absoluteString,
            method: .post,
            parameters: report,
            encoder: .json
        )
    }
}
