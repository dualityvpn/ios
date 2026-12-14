import Combine
import Foundation

@MainActor
final class RegistrationViewModel: ObservableObject {
    
    private enum Constants {
        static let platform = "apple"
    }
    
    @Published var isLoading = false
    @Published var isSignUPButtonDisabled = true
    private let authorizationRepository: AuthorizationRepositoryProtocol
    private let biometricService: BiometricServiceProtocol
    
#if !os(macOS)
    lazy var emailViewModel = OneFieldViewModel(placeholder: Loc.Fields.Email.title, keyboardType: .emailAddress, type: .email, onChangeText: { [weak self] text in self?.updateButtonDisabledStatus() })
#else
    lazy var emailViewModel = OneFieldViewModel(placeholder: Loc.Fields.Email.title, type: .email)
#endif
    lazy var passwordViewModel = OneFieldViewModel(placeholder: Loc.Fields.Password.title, isSecured: true, type: .password) { [weak self] password in
        self?.passwordConfirmationViewModel.makeConfirmPasswordValidation(password: password)
        self?.updateButtonDisabledStatus()
    }
    
    lazy var passwordConfirmationViewModel = OneFieldViewModel(placeholder: Loc.Fields.PasswordConfirm.title, isSecured: true, type: .confirmPassword) { [weak self] text in
        self?.makeConfirmPasswordValidation(confirmPassword: text)
        self?.updateButtonDisabledStatus()
    }
    
    lazy var tocViewModel = CheckboxDescriptionViewModel(
        text: Loc.SignUp.Registration.toC(Loc.Settings.termsOfService),
        linkText: Loc.Settings.termsOfService,
        linkURL: ServicesDI.shared.legalLinks.termsAndConditionsURL,
        style: .dark
    )
    lazy var privacyPolicyViewModel = CheckboxDescriptionViewModel(
        text: Loc.SignUp.Registration.privacy(Loc.SignUp.Registration.privacyPolicy),
        linkText: Loc.SignUp.Registration.privacyPolicy,
        linkURL: ServicesDI.shared.legalLinks.privacyPolicyURL,
        style: .dark
    )
    lazy var bandwidthViewModel = CheckboxDescriptionViewModel(
        text: Loc.SignUp.Registration.bandwidth(Loc.SignUp.Registration.bandwidthPolicy),
        linkText: Loc.SignUp.Registration.bandwidthPolicy,
        linkURL: ServicesDI.shared.legalLinks.bandwidthPolicyURL,
        style: .dark
    )
    
    init(
        authorizationRepository: AuthorizationRepository,
        biometricService: BiometricServiceProtocol,
        firstLaunchConfigurator: FirstLaunchConfigurator
    ) {
        self.authorizationRepository = authorizationRepository
        self.biometricService = biometricService
    }
    
    func didTapSignIn() {
        let uncheckedConsents = [tocViewModel, privacyPolicyViewModel, bandwidthViewModel].filter { !$0.isChecked }
        guard uncheckedConsents.isEmpty else {
            uncheckedConsents.forEach { $0.isError = true }
            PresentationDI.shared.toastHandler.showAlert(text: Loc.PolicyAcceptance.Error.description)
            return
        }

        registration()
    }
    
    private func registration() {
        let email: String = emailViewModel.text.normalizedEmail
        let password: String = passwordViewModel.text
        Task {
            let deviceToken = DeviceTokenModel(
                platform: Constants.platform,
                deviceId: ServicesDI.shared.storage.currentAPNsToken ?? ""
            )
            isLoading = true
            
            do {
                try await authorizationRepository.signUp(
                    using: "",
                    password: password,
                    email: email,
                    firstName: "",
                    lastName: "",
                    deviceToken: deviceToken
                )
                try? await biometricService.saveCredentials(username: email, password: password)
            } catch {
                if let errorModel = error as? ErrorModel {
                    // Use centralized error handling
                    ErrorActionHandler().handle(error: errorModel)

                    // For non-special-handled errors, show in form field
                    if !errorModel.requiresSpecialHandling {
                        emailViewModel.error = error.localizedDescription
                    }
                } else {
                    // For all other errors, show error message
                    emailViewModel.error = error.localizedDescription
                }
            }
            
            isLoading = false
        }
    }
    
    private func updateButtonDisabledStatus() {
        isSignUPButtonDisabled = checkTextInAllViewModel() || checkErrorInAllViewModel()
    }
    
    private func makeConfirmPasswordValidation(confirmPassword: String) {
        let password = passwordViewModel.text
        
        if confirmPassword != password && confirmPassword.count > 0{
            passwordConfirmationViewModel.error = Loc.FieldsErrors.Password.passwordsDontMatch
        } else {
            passwordConfirmationViewModel.error = nil
        }
    }
    
    private func checkTextInAllViewModel() -> Bool {
        emailViewModel.text.isEmpty || passwordViewModel.text.isEmpty || passwordConfirmationViewModel.text.isEmpty
    }
    
    private func checkErrorInAllViewModel() -> Bool {
        return !emailViewModel.error.isNil || !passwordViewModel.error.isNil || !passwordConfirmationViewModel.error.isNil
    }
    
    private func thereAnyErrorsInTextField() -> Bool {
        emailViewModel.emptyCheck()
        passwordViewModel.emptyCheck()
        passwordConfirmationViewModel.emptyCheck()
        
        if emailViewModel.error == nil, passwordViewModel.error == nil, passwordConfirmationViewModel.error == nil {
            return false
        } else {
            return true
        }
    }
}


