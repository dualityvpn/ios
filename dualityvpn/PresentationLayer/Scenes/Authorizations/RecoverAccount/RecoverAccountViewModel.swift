import Combine
import Foundation

@MainActor
final class RecoverAccountViewModel: ObservableObject {
    @Published var didSendEmailSuccess = false
    @Published var closePublished = false
    @Published var isLoading = false
    @Published var isResetButtonDisabled = true
    
    private let authorizationRepository: AuthorizationRepository
    
    #if os(iOS)
    lazy var emailViewModel = OneFieldViewModel(placeholder: Loc.Fields.Email.title, keyboardType: .emailAddress, type: .loginEmail) { [weak self] _ in
        self?.updateButtonDisabledStatus()
    }
    #else
    lazy var emailViewModel = OneFieldViewModel(placeholder: Loc.Fields.Email.title, type: .loginEmail)
    #endif
    
    init(authorizationRepository: AuthorizationRepository) {
        self.authorizationRepository = authorizationRepository
    }

    func didTapRecover() {
        let email = emailViewModel.text.normalizedEmail
        
        if email.isEmpty {
            emailViewModel.error = Loc.FieldsErrors.Email.isEmpty
        }

        if emailViewModel.error == nil {
            Task {
                do {
                    isLoading = true
                    try await authorizationRepository.recoverAccout(using: email)
                    isLoading = false
                    delayExit()
                } catch {
                    isLoading = false
                    PresentationDI.shared.toastHandler.showAlert(error: error)
                }
            }
        }
    }
    
    private func delayExit() {
        didSendEmailSuccess = true
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            self.closePublished = true
        }
    }
    
    private func updateButtonDisabledStatus() {
        isResetButtonDisabled = emailViewModel.text.normalizedEmail.isEmpty || emailViewModel.error.isNotNil
    }
}

