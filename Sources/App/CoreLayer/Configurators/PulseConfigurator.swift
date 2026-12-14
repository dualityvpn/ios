import Pulse
import PulseUI

final class PulseConfigurator: AppConfiguratorProtocol {
    func configure() {
        Experimental.URLSessionProxy.shared.isEnabled = true
    }
}
