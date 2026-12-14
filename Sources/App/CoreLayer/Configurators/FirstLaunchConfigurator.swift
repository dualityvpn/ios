import CoreLayer
import UserDefaults
import Foundation

final class FirstLaunchConfigurator: AppConfiguratorProtocol {
    private var isFirstLaunch = GlobalUserDefaults.ifFirstLaunch
    let keychainWrapper: KeychainWrapperProtocol
    
    init(keychainWrapper: KeychainWrapperProtocol) {
        self.keychainWrapper = keychainWrapper
    }
    
    func firstLaunchCompleted() {
        isFirstLaunch.wrappedValue = false
    }
    
    func getFirstLaunchStatus() -> Bool {
        isFirstLaunch.wrappedValue
    }
    
    func configure() {
        if let userProfile = GlobalUserDefaults.userProfileStorage.wrappedValue,
           !userProfile.isDeveloper {
            try? FileManager().removeItem(at: GlobalConstants.XTLSLogs.xtlsURL)
        }
        
        if isFirstLaunch.wrappedValue {
            ServicesDI.shared.keychainWrapper.jwtModel = nil
        }
    }
}
