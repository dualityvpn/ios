import Foundation
import Logger

final class AssertationConfigurator: AppConfiguratorProtocol {
    func configure() {
        AssertionLogger.shared.addHandler(CrashlyticsNonFatalLogger())
    }
}
