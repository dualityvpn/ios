import Combine
import Foundation

@MainActor
final class ChangePasswordViewModel: ObservableObject {
    @Published var didUpdatePasswordSuccess = false
    @Published var isUpdateButtonDisabled = true
    
    lazy var currentPasswordField = OneFieldViewModel(placeholder: Loc.Account.yourCurrentPassword, isSecured: true, onChangeText: { [weak self] text in self?.updateButtonDisabledStatus()
    })
    lazy var newPasswordField = OneFieldViewModel(placeholder: Loc.ChangePassword.newPassword, isSecured: true, type: .password, isNewPassword: true) { [weak self] password in
        self?.confirmPasswordField.makeConfirmPasswordValidation(password: password)
        self?.updateButtonDisabledStatus()
    }
    lazy var confirmPasswordField = OneFieldViewModel(placeholder: Loc.ChangePassword.repeatPassword, isSecured: true, type: .confirmPassword, isNewPassword: true) { [weak self] text in
        self?.makeConfirmPasswordValidation(confirmPassword: text)
        self?.updateButtonDisabledStatus()
    }
    
    private let profileService: ProfileServiceProtocol
    private let biometricService: BiometricServiceProtocol
    
    init(profileService: ProfileServiceProtocol, biometricService: BiometricServiceProtocol) {
        self.profileService = profileService
        self.biometricService = biometricService
    }
    
    func didTapUpdatePassword() {
        let currentPassword = currentPasswordField.text
        let newPassword = newPasswordField.text
        let confirmPassword = confirmPasswordField.text
        
        if !thereAnyErrorsInTextField() {
            Task {
                do {
                    try await profileService.changePassword(
                        newPassword: newPassword,
                        currentPassword: currentPassword,
                        repeatPassword: confirmPassword
                    )
                    try? await biometricService.changePassword(newPassword: newPassword)
                    didUpdatePasswordSuccess = true
                } catch {
                    newPasswordField.error = error.localizedDescription
                }
            }
        }
    }
    
    private func thereAnyErrorsInTextField() -> Bool {
        let currentPassword = currentPasswordField.text
        let newPassword = newPasswordField.text
        let confirmPassword = confirmPasswordField.text
        
        if currentPassword.count == 0 {
            currentPasswordField.error = TextValidationError.passwordIsEmpty.description
            return true
        }
        
        newPasswordField.textValidation(text: newPassword)
        makeConfirmPasswordValidation(confirmPassword: confirmPassword)
        
        if currentPassword.isNotEmpty, newPasswordField.error == nil, confirmPasswordField.error == nil, currentPasswordField.error == nil  {
            return false
        } else {
            return true
        }
    }
    
    private func makeConfirmPasswordValidation(confirmPassword: String?) {
        
        let password = newPasswordField.text
        
        if confirmPassword != password {
            confirmPasswordField.error = Loc.FieldsErrors.Password.passwordsDontMatch
        } else {
            confirmPasswordField.error = nil
        }
    }
    
    private func updateButtonDisabledStatus() {
        isUpdateButtonDisabled = checkTextInAllViewModel() || checkErrorInAllViewModel()
    }
    
    private func checkTextInAllViewModel() -> Bool {
        currentPasswordField.text.isEmpty || newPasswordField.text.isEmpty || confirmPasswordField.text.isEmpty
    }
    
    private func checkErrorInAllViewModel() -> Bool {
        return !currentPasswordField.error.isNil || !newPasswordField.error.isNil || !confirmPasswordField.error.isNil
    }
    
}
