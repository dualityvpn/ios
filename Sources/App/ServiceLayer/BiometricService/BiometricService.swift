import LocalAuthentication
import KeychainSwift

struct Credentials: Codable {
    var username: String
    var password: String
}

protocol BiometricServiceProtocol {
    var canLogWithBiometrics: Bool { get }
    
    func saveCredentials(username: String, password: String) async throws
    func changePassword(newPassword: String) async throws
    func getCredentials() async throws -> Credentials
    func removeCredentials() throws
    func getImageNameBiometricType() -> String
}

final class BiometricService: BiometricServiceProtocol {
    
    private enum Constants {
        static let faceID = "faceid"
        static let touchID = "touchid"
        static let notFound = "xmark"
    }
    
    private let keychain: KeychainWrapperProtocol
    private var context = LAContext()
    private var dualityAppViewModel: DualityAppViewModelProtocol
    
    init(keychain: KeychainWrapperProtocol, dualityAppViewModel: DualityAppViewModelProtocol) {
        self.keychain = keychain
        self.dualityAppViewModel = dualityAppViewModel
    }
    
    var canLogWithBiometrics: Bool {
        context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil) && keychain.credentials.isNotNil
    }
    
    func saveCredentials(username: String, password: String) async throws {
        try await requestBiometricPermission()
        let account: Credentials = .init(username: username, password: password)
        keychain.credentials = account
    }
    
    func changePassword(newPassword: String) async throws {
        guard canLogWithBiometrics else { return }
        
        let oldCredentials = try await getCredentials()
        try await saveCredentials(username: oldCredentials.username, password: newPassword)
    }
    
    func getCredentials() async throws -> Credentials {
        try await requestBiometricPermission()
        
        guard let account: Credentials = try? keychain.getValue(for: KeychainNetworkConstants.userBiometricDataKey) else {
            throw KeychainError.empty
        }
        return account
    }
    
    func removeCredentials() throws {
        do {
            try keychain.deleteValue(for: KeychainNetworkConstants.userBiometricDataKey)
        } catch {
            throw KeychainError.empty
        }
        
    }
    
    func getImageNameBiometricType() -> String {
        switch context.biometryType {
        case .faceID:
            return Constants.faceID
        case .touchID:
            return Constants.touchID
        default:
            return Constants.notFound
        }
    }
    
    private func requestBiometricPermission() async throws {
#if os(macOS)
        DispatchQueue.main.async { [weak self] in
            self?.dualityAppViewModel.isMenuPresented = false
        }
        defer {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
                self?.dualityAppViewModel.isMenuPresented = true
            }
        }
#endif
        
        var error: NSError?
        context = LAContext() // It needs to be updated so that it prompts the user for biometrics every time
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            let reason = "Identify yourself!"
            do {
                try await context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason)
            } catch {
                throw error
            }
        } else {
            throw KeychainError.empty
        }
    }
    
}
