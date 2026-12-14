import Foundation

final class VersionCheckerConfigurator: AppConfiguratorProtocol {
    let clientRepository: ClientRepositoryProtocol
    
    init( clientRepository: ClientRepositoryProtocol) {
        self.clientRepository = clientRepository
    }
    
    func configure() {
        clientRepository.updateValidVersion()
    }
}
