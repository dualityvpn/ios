
import Foundation

final class ConnectivityHostConfigurator: AppConfiguratorProtocol {
    init(service: ConnectivityHostsService) {
        self.service = service
    }
    
    private let service: ConnectivityHostsService
    

    func configure() {
        service.requestNewConfiguration()
    }
}
