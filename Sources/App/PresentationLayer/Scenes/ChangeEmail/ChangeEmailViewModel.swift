import Combine
import Foundation

@MainActor
final class ChangeEmailViewModel: ObservableObject {
    @Published var didChangeEmailSuccess = false
    @Published var isUpdateButtonDisabled = true
    
#if os(iOS)
    lazy var emailViewModel = OneFieldViewModel(placeholder: Loc.Account.yourNewEmail, keyboardType: .emailAddress, type: .email, onChangeText: { [weak self] text in self?.updateButtonDisabledStatus()
    })
#elseif os(macOS)
    lazy var emailViewModel = OneFieldViewModel(placeholder: Loc.Account.yourNewEmail, type: .email)
#endif
    
    lazy var emailPasswordConfirmationViewModel = OneFieldViewModel(placeholder: Loc.Account.yourCurrentPassword, isSecured: true, onChangeText: { [weak self] text in self?.updateButtonDisabledStatus()
    })
    
    private let profileService: ProfileServiceProtocol
    
    init(profileService: ProfileServiceProtocol) {
        self.profileService = profileService
    }
    
    func didTapUpdateEmail() {
        let email = emailViewModel.text.normalizedEmail
        
        emailViewModel.emptyCheck()
        emailPasswordConfirmationViewModel.emptyCheck()
        
        if emailViewModel.error == nil && emailPasswordConfirmationViewModel.error == nil {
            Task {
                do {
                    try await profileService.changeEmail(newEmail: email)
                    didChangeEmailSuccess = true
                } catch {
                    emailViewModel.error = error.localizedDescription
                }
            }
        }
    }
    
    private func updateButtonDisabledStatus() {
        isUpdateButtonDisabled = checkTextInAllViewModel() || checkErrorInAllViewModel()
    }
    
    private func checkTextInAllViewModel() -> Bool {
        emailViewModel.text.isEmpty || emailPasswordConfirmationViewModel.text.isEmpty
    }
    
    private func checkErrorInAllViewModel() -> Bool {
        return !emailViewModel.error.isNil || !emailPasswordConfirmationViewModel.error.isNil
    }
}

