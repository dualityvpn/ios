import Foundation

public protocol AppConfiguratorProtocol {
    func configure()
}

final class AppConfigurator {
    init() {
        configure()
    }
    private let configurators: [AppConfiguratorProtocol] = [
        ServicesDI.shared.firebaseConfigurator,
//        ServicesDI.shared.sentryConfigurator,
        ServicesDI.shared.assertationConfigurator,
        ServicesDI.shared.firstLaunchConfigurator,
        ServicesDI.shared.pulseConfigurator,
        ServicesDI.shared.subscriptionsConfigurator,
        ServicesDI.shared.navigationBarConfigurator,
        ServicesDI.shared.innerNotificationHandler,
        ServicesDI.shared.connectivityHostConfigurator,
        ServicesDI.shared.versionCheckerConfigurator,
        ServicesDI.shared.appsFlyerConfigurator
    ]
    
    func configure() {
        configurators.forEach {
            $0.configure()
        }
    }
}
