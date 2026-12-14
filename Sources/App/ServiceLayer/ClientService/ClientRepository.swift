import Foundation

protocol ClientRepositoryProtocol {
    var clientFeaturesPublisher: Published<ClientFeatures?>.Publisher { get }
    var versionPublisher: Published<ClientVersion?>.Publisher { get }
    
    func updateValidVersion()
}

final class ClientRepository: ClientRepositoryProtocol {
    var clientFeaturesPublisher: Published<ClientFeatures?>.Publisher { $features }
    var versionPublisher: Published<ClientVersion?>.Publisher { $version }
    
    @Published var features: ClientFeatures?
    @Published var version: ClientVersion?
    
    let clientService: ClientServiceProtocol
    
    init(clientService: ClientServiceProtocol) {
        self.clientService = clientService
        
        Task {
            await updateAvailableFeatures()
        }
    }
    
    func updateValidVersion() {
        Task {
            version = try await clientService.getLatestVersion()
        }
    }
    
    private func updateAvailableFeatures() async {
        features = try? await clientService.getAvailableFeatures()
    }
    
}
