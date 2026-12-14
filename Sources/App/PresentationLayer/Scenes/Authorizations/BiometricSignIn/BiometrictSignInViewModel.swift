import Foundation
import Logger

final class BiometrictSignInViewModel: ObservableObject {
    
    private let biometricService: BiometricServiceProtocol
    private let authorizationRepository: AuthorizationRepositoryProtocol
    
    init(biometricService: BiometricServiceProtocol, authorizationRepository: AuthorizationRepositoryProtocol) {
        self.biometricService = biometricService
        self.authorizationRepository = authorizationRepository
    }
    
    @MainActor
    func tapLogin() {
        Task {
            do {
                let account = try await biometricService.getCredentials()
                
                try await authorizationRepository.signIn(using: account.username, password: account.password)
            } catch {
                PresentationDI.shared.toastHandler.showAlert(error: error)
            }
        }
    }
    
    func getBiometricType() -> String {
        biometricService.getImageNameBiometricType()
    }
    
    func tapLogout() {
        try? biometricService.removeCredentials()
        authorizationRepository.logout(force: true)
    }
}
