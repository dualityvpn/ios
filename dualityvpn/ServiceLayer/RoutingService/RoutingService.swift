import Foundation

protocol RoutingServiceProtocol {
    func getAvailableList() async throws -> AvailableRoutesResponseModel
}

final class RoutingService: RoutingServiceProtocol {
    
    private enum Constants {
        static var availableRoutesURL: URL { defaultEndpoint.wrappedValue.version(.v2).appending(path: "vpn/availableRoutes") }
    }
    
    private let jsonDecoder = JSONDecoder()
    private let networkManager: NetworkManager
    
    init(networkManager: NetworkManager) {
        self.networkManager = networkManager
    }
    
    func getAvailableList() async throws -> AvailableRoutesResponseModel {
        return try await networkManager.executeRequest(
            url: Constants.availableRoutesURL.absoluteString,
            method: .get,
            encoder: .urlEncodedForm
        )
    }
}
