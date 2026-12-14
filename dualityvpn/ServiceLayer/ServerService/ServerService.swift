import Foundation

protocol ServerServiceProtocol {
    func getServersAvailability() async throws -> [RemoteVPNServer]
}

final class ServerService: ServerServiceProtocol {
    private let networkManager: NetworkManager
    
    private enum Constants {
        static var availabilityURL: URL { defaultEndpoint.wrappedValue.version(.v2).appending(path: "vpn/availability") }
    }
    
    init(networkManager: NetworkManager) {
        self.networkManager = networkManager
    }
    
    func getServersAvailability() async throws -> [RemoteVPNServer] {
        try await networkManager.executeRequest(
            url: Constants.availabilityURL.absoluteString,
            method: .get,
            encoder: .urlEncodedForm
        )
    }
    
}
