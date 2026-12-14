import Foundation
import Firebase
import FirebaseCore
import FirebaseAuth
import GoogleSignIn
#if os(iOS)
import UIKit
#elseif os(macOS)
import AppKit
#endif
import AuthenticationServices

protocol SocialAuthServiceProtocol {
    func getGoogleIDToken() async -> String?
    func performAppleSignIn(delegate: ASAuthorizationControllerDelegate & ASAuthorizationControllerPresentationContextProviding)
    func handleAppleSignInResult(
        authorization: ASAuthorization,
        authRepository: AuthorizationRepositoryProtocol,
        onLoading: @escaping (Bool) -> Void,
        onError: @escaping (String) -> Void
    )
    func handleAppleSignInCancelled()
    func generateDeviceFingerprint() -> String
    #if os(macOS)
    func getAppleSignInPresentationAnchor() -> NSWindow
    #endif
}

final class SocialAuthService: SocialAuthServiceProtocol {

    #if os(macOS)
    private var dualityAppViewModel: DualityAppViewModelProtocol
    private var appleSignInWindow: NSWindow?

    init(dualityAppViewModel: DualityAppViewModelProtocol) {
        self.dualityAppViewModel = dualityAppViewModel
    }

    func getAppleSignInWindow() -> NSWindow {
        if appleSignInWindow == nil {
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 1, height: 1),
                styleMask: [.borderless],
                backing: .buffered,
                defer: false
            )
            window.isReleasedWhenClosed = false
            window.level = .floating
            window.center()
            appleSignInWindow = window
        }
        appleSignInWindow?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        return appleSignInWindow!
    }

    func closeAppleSignInWindow() {
        DispatchQueue.main.async { [weak self] in
            self?.appleSignInWindow?.orderOut(nil)
        }
    }

    func getAppleSignInPresentationAnchor() -> NSWindow {
        return getAppleSignInWindow()
    }
    #else
    init() {}
    #endif

    func generateDeviceFingerprint() -> String {
        globalGenerateDeviceFingerprint()
    }

    func handleAppleSignInResult(
        authorization: ASAuthorization,
        authRepository: AuthorizationRepositoryProtocol,
        onLoading: @escaping (Bool) -> Void,
        onError: @escaping (String) -> Void
    ) {
        if let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential {
            Task {
                defer {
                    #if os(macOS)
                    // Close helper window and restore MenuBarExtra after Apple Sign-In completes
                    self.closeAppleSignInWindow()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
                        self?.dualityAppViewModel.isMenuPresented = true
                    }
                    #endif
                }
                do {
                    onLoading(true)

                    guard let identityToken = appleIDCredential.identityToken,
                          let idTokenString = String(data: identityToken, encoding: .utf8) else {
                        onLoading(false)
                        onError("Failed to get Apple ID token")
                        return
                    }

                    print("🍎 APPLE DEBUG - Apple ID Token (first 50 chars): \(String(idTokenString.prefix(50)))...")

                    guard FirebaseApp.app() != nil else {
                        logNonFatal("Sign in with Apple needs Firebase, which is not configured")
                        onLoading(false)
                        onError("Sign in with Apple is not available in this build")
                        return
                    }

                    // Sign into Firebase Auth with Apple credentials
                    let credential = OAuthProvider.credential(providerID: .apple, idToken: idTokenString)

                    let authResult = try await Auth.auth().signIn(with: credential)

                    // Get Firebase ID token
                    let firebaseIdToken = try await authResult.user.getIDTokenResult()

                    let fingerprint = generateDeviceFingerprint()

                    try await authRepository.signInWithFirebase(
                        idToken: firebaseIdToken.token,
                        fingerprint: fingerprint
                    )
                    onLoading(false)
                } catch {
                    onLoading(false)
                    onError("Apple Sign-In failed: \(error.localizedDescription)")
                }
            }
        }
    }

    func getGoogleIDToken() async -> String? {
        return await withCheckedContinuation { continuation in
            // Ensure UI operations happen on main thread
            Task { @MainActor in
                // Configure Google Sign-In
                
                guard let clientID = FirebaseApp.app()?.options.clientID else {
                    logNonFatal("Google sign-in needs Firebase, which is not configured")
                    continuation.resume(returning: nil)
                    return
                }

                let config = GIDConfiguration(clientID: clientID)
                GIDSignIn.sharedInstance.configuration = config

                // Get the presenting view controller
                
#if os(iOS)
                guard let presentingViewController = DualityAppAlias.shared.presentingViewController?.rootViewController else {
                    fatalError()
                }

#elseif os(macOS)
                guard let presentingViewController = DualityAppAlias.shared.presentingViewController else {
                    fatalError()
                }

#endif

                // Initiate Google Sign-In
                GIDSignIn.sharedInstance.signIn(withPresenting: presentingViewController) { result, error in
                    if let error = error {
                        print("Google Sign-In error: \(error.localizedDescription)")
                        continuation.resume(returning: nil)
                        return
                    }

                    guard let user = result?.user,
                          let googleIdToken = user.idToken?.tokenString else {
                        fatalError("Failed to get Google ID token")
                    }

                    // Create Firebase credential and sign in to get Firebase ID token
                    let credential = GoogleAuthProvider.credential(
                        withIDToken: googleIdToken,
                        accessToken: user.accessToken.tokenString
                    )

                    Auth.auth().signIn(with: credential) { authResult, error in
                        if let error = error {
                            fatalError("Firebase Auth error: \(error.localizedDescription)")
                        }

                        // Get Firebase ID token
                        authResult?.user.getIDToken { firebaseIdToken, error in
                            if let error = error {
                                fatalError("Failed to get Firebase ID token: \(error.localizedDescription)")
                            }

                            guard let firebaseIdToken = firebaseIdToken else {
                                fatalError("Firebase ID token is nil")
                            }

                            continuation.resume(returning: firebaseIdToken)
                        }
                    }
                }
            }
        }
    }

    func performAppleSignIn(delegate: ASAuthorizationControllerDelegate & ASAuthorizationControllerPresentationContextProviding) {
        #if os(macOS)
        // Hide MenuBarExtra before presenting Apple Sign-In
        DispatchQueue.main.async { [weak self] in
            self?.dualityAppViewModel.isMenuPresented = false
        }

        // Delay to allow menu to close before presenting auth
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            let request = ASAuthorizationAppleIDProvider().createRequest()
            request.requestedScopes = [.fullName, .email]

            let authorizationController = ASAuthorizationController(authorizationRequests: [request])
            authorizationController.delegate = delegate
            authorizationController.presentationContextProvider = delegate
            authorizationController.performRequests()
        }
        #else
        let request = ASAuthorizationAppleIDProvider().createRequest()
        request.requestedScopes = [.fullName, .email]

        let authorizationController = ASAuthorizationController(authorizationRequests: [request])
        authorizationController.delegate = delegate
        authorizationController.presentationContextProvider = delegate
        authorizationController.performRequests()
        #endif
    }

    func handleAppleSignInCancelled() {
        #if os(macOS)
        // Close helper window and restore MenuBarExtra when Apple Sign-In is cancelled
        closeAppleSignInWindow()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
            self?.dualityAppViewModel.isMenuPresented = true
        }
        #endif
    }
}


#if os(iOS)
typealias DualityAppAlias = UIApplication
#elseif os(macOS)
typealias DualityAppAlias = NSApplication
#endif

func globalGenerateDeviceFingerprint() -> String {
    var deviceId: String
    var systemVersion: String
    var model: String
    
#if os(iOS)
    // iOS implementation
    let device = UIDevice.current
    deviceId = device.identifierForVendor?.uuidString ?? UUID().uuidString
    systemVersion = device.systemVersion
    model = device.model
    
#elseif os(macOS)
    // macOS implementation
    deviceId = getMacHardwareUUID() ?? UUID().uuidString
    
    let osVersion = ProcessInfo.processInfo.operatingSystemVersion
    systemVersion = "\(osVersion.majorVersion).\(osVersion.minorVersion).\(osVersion.patchVersion)"
    
    model = Host.current().localizedName ?? "Mac"
#endif
    
    let fingerprint = "\(deviceId)-\(systemVersion)-\(model)"
    return fingerprint.data(using: .utf8)?.base64EncodedString() ?? UUID().uuidString
}

#if os(macOS)
/// Retrieves the Mac hardware UUID from the IORegistry
private func getMacHardwareUUID() -> String? {
    let platformExpert = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("IOPlatformExpertDevice"))
    defer { IOObjectRelease(platformExpert) }
    
    guard platformExpert != 0 else { return nil }
    
    if let cfUUID = IORegistryEntryCreateCFProperty(
        platformExpert,
        "IOPlatformUUID" as CFString,
        kCFAllocatorDefault,
        0
    )?.takeUnretainedValue() as? String {
        return cfUUID
    }
    
    return nil
}
#endif

#if os(iOS)
extension UIApplication {
    var presentingViewController: UIWindow? {
        UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap({ $0.windows })
            .first(where: { $0.isKeyWindow })
    }
}
#elseif os(macOS)
extension NSApplication {
    var presentingViewController: NSWindow? {
        NSApplication.shared.keyWindow ?? NSApplication.shared.windows.first
    }
}
#endif
