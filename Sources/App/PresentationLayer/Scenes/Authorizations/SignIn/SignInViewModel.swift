import Combine
import Foundation
import Firebase
import FirebaseAuth
#if os(iOS)
import UIKit
#endif
import AuthenticationServices

@MainActor
final class SignInViewModel: NSObject, ObservableObject {
    
    @Published var isLoading = false
    @Published var isLoginButtonDisabled = true
    @Published var errorMessage: String?
    @Published var showError = false
    private var authorizationRepository: AuthorizationRepositoryProtocol
    private var biometricService: BiometricServiceProtocol
    private var socialAuthService: SocialAuthServiceProtocol
    lazy var usernameViewModel = OneFieldViewModel(placeholder: Loc.Fields.Email.title, onChangeText: { [weak self] text in self?.updateButtonDisabledStatus() })
    lazy var passwordViewModel = OneFieldViewModel(placeholder: Loc.Fields.Password.title, isSecured: true, onChangeText: { [weak self] text in self?.updateButtonDisabledStatus() })
    
    init(
        authorizationRepository: AuthorizationRepositoryProtocol,
        biometricService: BiometricServiceProtocol,
        socialAuthService: SocialAuthServiceProtocol
    ) {
        self.authorizationRepository = authorizationRepository
        self.biometricService = biometricService
        self.socialAuthService = socialAuthService
    }
    
    func didTapSignIn() {
        if usernameViewModel.text.normalizedEmail.isEmpty {
            usernameViewModel.error = Loc.FieldsErrors.Email.isEmpty
            return
        }
        
        if passwordViewModel.text.isEmpty {
            passwordViewModel.error = Loc.FieldsErrors.Password.isEmpty
            return
        }
        authorization()
    }
    
    private func updateButtonDisabledStatus() {
        isLoginButtonDisabled = passwordViewModel.text.isEmpty || usernameViewModel.text.normalizedEmail.isEmpty
    }
    
    private func authorization() {
        let username = usernameViewModel.text.normalizedEmail
        let password = passwordViewModel.text
        Task {
            do {
                isLoading = true
                try await authorizationRepository.signIn(
                    using: username,
                    password: password
                )
                try? await biometricService.saveCredentials(username: username, password: password)
                isLoading = false
            } catch {
                isLoading = false
                showErrorMessage(error.localizedDescription)
            }
        }
    }
    
    func signInWithGoogle() {
        Task {
            do {
                isLoading = true

                guard let googleIDToken = await socialAuthService.getGoogleIDToken() else {
                    isLoading = false
                    showErrorMessage("Google Sign-In was cancelled or failed")
                    return
                }

                let fingerprint = socialAuthService.generateDeviceFingerprint()

                try await authorizationRepository.signInWithFirebase(
                    idToken: googleIDToken,
                    fingerprint: fingerprint
                )
                isLoading = false
            } catch {
                isLoading = false
                showErrorMessage("Google Sign-In failed: \(error.localizedDescription)")
            }
        }
    }
    
    func signInWithApple() {
        socialAuthService.performAppleSignIn(delegate: self)
    }

    func handleAppleSignInResult(_ result: Result<ASAuthorization, Error>) {
        switch result {
        case .success(let authorization):
            socialAuthService.handleAppleSignInResult(
                authorization: authorization,
                authRepository: authorizationRepository,
                onLoading: { [weak self] loading in
                    Task { @MainActor in
                        self?.isLoading = loading
                    }
                },
                onError: { [weak self] error in
                    Task { @MainActor in
                        self?.showErrorMessage(error)
                    }
                }
            )
        case .failure(let error):
            if let authError = error as? ASAuthorizationError, authError.code == .canceled {
                // User canceled, don't show error
                return
            }
            showErrorMessage("Apple Sign-In failed: \(error.localizedDescription)")
        }
    }
    
    
    private func showErrorMessage(_ message: String) {
        errorMessage = message
        showError = true
    }
    
    func dismissError() {
        showError = false
        errorMessage = nil
    }
}

// MARK: - ASAuthorizationControllerDelegate
extension SignInViewModel: ASAuthorizationControllerDelegate {
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        socialAuthService.handleAppleSignInResult(
            authorization: authorization,
            authRepository: authorizationRepository,
            onLoading: { [weak self] loading in
                Task { @MainActor in
                    self?.isLoading = loading
                }
            },
            onError: { [weak self] error in
                Task { @MainActor in
                    self?.showErrorMessage(error)
                }
            }
        )
    }

    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        isLoading = false
        socialAuthService.handleAppleSignInCancelled()
        if let error = error as? ASAuthorizationError {
            switch error.code {
            case .canceled:
                // User canceled, don't show error
                break
            default:
                showErrorMessage("Apple Sign-In failed: \(error.localizedDescription)")
            }
        } else {
            showErrorMessage("Apple Sign-In failed: \(error.localizedDescription)")
        }
    }
}

// MARK: - ASAuthorizationControllerPresentationContextProviding
extension SignInViewModel: ASAuthorizationControllerPresentationContextProviding {
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
#if os(iOS)
        return UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow } ?? UIWindow()
#elseif os(macOS)
        return socialAuthService.getAppleSignInPresentationAnchor()
#endif
    }
}


