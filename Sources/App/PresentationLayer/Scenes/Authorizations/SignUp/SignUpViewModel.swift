import Combine
import Foundation
import Firebase
import FirebaseAuth
#if os(iOS)
import UIKit
#elseif os(macOS)
import AppKit
#endif
import AuthenticationServices

@MainActor
final class SignUpViewModel: NSObject, ObservableObject {

    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showError = false

    private var authorizationRepository: AuthorizationRepositoryProtocol
    private var socialAuthService: SocialAuthServiceProtocol

    init(
        authorizationRepository: AuthorizationRepositoryProtocol,
        socialAuthService: SocialAuthServiceProtocol
    ) {
        self.authorizationRepository = authorizationRepository
        self.socialAuthService = socialAuthService
    }

    func signUpWithGoogle() {
        Task {
            do {
                isLoading = true

                guard let googleIDToken = await socialAuthService.getGoogleIDToken() else {
                    isLoading = false
                    showErrorMessage("Google Sign-Up was cancelled or failed")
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
                showErrorMessage("Google Sign-Up failed: \(error.localizedDescription)")
            }
        }
    }

    func signUpWithApple() {
        socialAuthService.performAppleSignIn(delegate: self)
    }

    func handleAppleSignUpResult(_ result: Result<ASAuthorization, Error>) {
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
            showErrorMessage("Apple Sign-Up failed: \(error.localizedDescription)")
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
extension SignUpViewModel: ASAuthorizationControllerDelegate {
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
                showErrorMessage("Apple Sign-Up failed: \(error.localizedDescription)")
            }
        } else {
            showErrorMessage("Apple Sign-Up failed: \(error.localizedDescription)")
        }
    }
}

// MARK: - ASAuthorizationControllerPresentationContextProviding
extension SignUpViewModel: ASAuthorizationControllerPresentationContextProviding {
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

