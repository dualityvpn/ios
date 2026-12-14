import Foundation
import KeychainSwift
import Alamofire
import SubscriptionService

enum AuthorizationState {
    case authorized
    case nonAuthorized
    case biometricAuthorized
    case firstLaunch
}

protocol AuthorizationRepositoryProtocol {
    var statePublisher: Published<AuthorizationState>.Publisher { get }

    var state: AuthorizationState { get }
    
    func signIn(using username: String, password: String) async throws 
    
    func signInWithFirebase(idToken: String, fingerprint: String) async throws
    
    func signUp(
        using username: String,
        password: String,
        email: String,
        firstName: String,
        lastName: String,
        deviceToken: DeviceTokenModel
    ) async throws
    
    
    /// Change authorisation state. In biometrical case - remove everyting and take data from keychain
    /// - Parameter force: Skipping biometric state
    func logout(force: Bool)
}

final class AuthorizationRepository: AuthorizationRepositoryProtocol {
    @Published var state: AuthorizationState
    var statePublisher: Published<AuthorizationState>.Publisher { $state }
    
    private let jsonEncoder = JSONEncoder()
    private let jsonDecoder = JSONDecoder()
    private let keychain: KeychainWrapperProtocol
    private let biometricService: BiometricServiceProtocol
    private let authorizationService: AuthorizationServiceProtocol
    private let subscriptionService: SubscriptionService
    private let authenticationinterceptor: AuthenticationInterceptor<JWTAuthenticator>
    private let appStorage: DualityAppStorage
    private let profileService: ProfileServiceProtocol
    private let firstLaunchConfigurator: FirstLaunchConfigurator
    
    init(
        authorizationService: AuthorizationServiceProtocol,
        profileService: ProfileServiceProtocol,
        keychain: KeychainWrapperProtocol,
        biometricService: BiometricServiceProtocol,
        authenticationinterceptor: AuthenticationInterceptor<JWTAuthenticator>,
        appStorage: DualityAppStorage,
        subscriptionService: SubscriptionService,
        firstLaunchConfigurator: FirstLaunchConfigurator
    ) {
        self.authorizationService = authorizationService
        self.profileService = profileService
        self.keychain = keychain
        self.authenticationinterceptor = authenticationinterceptor
        self.appStorage = appStorage
        self.subscriptionService = subscriptionService
        self.biometricService = biometricService
        self.firstLaunchConfigurator = firstLaunchConfigurator
        if keychain.credentials.isNotNil && biometricService.canLogWithBiometrics && keychain.jwtModel.isNil {
            self.state = .biometricAuthorized
        } else if firstLaunchConfigurator.getFirstLaunchStatus(){
            self.state = .firstLaunch
        } else {
            self.state = keychain.jwtModel.isNil ? .nonAuthorized : .authorized
        }
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.receiveUnathorizedNotification(_:)),
            name: NetworkNotificationNames.unathorizedMessage,
            object: nil
        )
    }
    
    func signUp(
        using username: String,
        password: String,
        email: String,
        firstName: String,
        lastName: String,
        deviceToken: DeviceTokenModel
    ) async throws {
        // Read referral data from storage before signup
        let referralCode = GlobalUserDefaults.promoCodeStorage.wrappedValue
        let referrerUserId = GlobalUserDefaults.referIDStorage.wrappedValue

        let authorization = try await authorizationService.signUp(
            using: username,
            password: password,
            email: email,
            firstName: firstName,
            lastName: lastName,
            deviceToken: deviceToken,
            referralCode: referralCode,
            referrerUserId: referrerUserId
        )

        try saveCredentials(credentials: authorization)

        // Clear referral data after successful signup
        GlobalUserDefaults.promoCodeStorage.wrappedValue = nil
        GlobalUserDefaults.referIDStorage.wrappedValue = nil

        updateDeviceIfNeeded()
        firstLaunchConfigurator.firstLaunchCompleted()
        setState(state: .authorized)
    }
    
    func signIn(using username: String, password: String) async throws {
        let authorization = try await authorizationService.signIn(using: username, password: password)
        firstLaunchConfigurator.firstLaunchCompleted()
        try saveCredentials(credentials: authorization)
        updateDeviceIfNeeded()
        setState(state: .authorized)

        // Apply stored referral code if available
        Task {
            await applyStoredReferralCode()
        }
    }
    
    func signInWithFirebase(idToken: String, fingerprint: String) async throws {
        // Read referral data from storage before signin
        let referralCode = GlobalUserDefaults.promoCodeStorage.wrappedValue
        let referrerUserId = GlobalUserDefaults.referIDStorage.wrappedValue

        let authorization = try await authorizationService.signInWithFirebase(
            idToken: idToken,
            fingerprint: fingerprint,
            referralCode: referralCode,
            referrerUserId: referrerUserId
        )
        firstLaunchConfigurator.firstLaunchCompleted()
        try saveCredentials(credentials: authorization)

        // Clear referral data after successful signin
        GlobalUserDefaults.promoCodeStorage.wrappedValue = nil
        GlobalUserDefaults.referIDStorage.wrappedValue = nil

        updateDeviceIfNeeded()
        setState(state: .authorized)
    }
    
    private func updateDeviceIfNeeded() {
        Task {
            if let apnsToken = appStorage.currentAPNsToken {
                try? await profileService.updateDevice(token: apnsToken)
            }
        }
    }
    
    private func saveCredentials(credentials: JWTResponseModel) throws {
        keychain.jwtModel = credentials

        authenticationinterceptor.credential = credentials
    }
    
    func recoverAccout(using email: String) async throws {
        try await authorizationService.recover(using: email)
    }
    
    func logout(force: Bool) {
        if biometricService.canLogWithBiometrics && !force {
            setState(state: .biometricAuthorized)
        } else {
            setState(state: .nonAuthorized)
        }
    }
    
    func setState(state: AuthorizationState) {
        switch state {
        case .authorized:
            break
        case .nonAuthorized, .firstLaunch:
            ServicesDI.shared.routingRepository.flushUserRouting()
            fallthrough
        case .biometricAuthorized:
            Task {
                try? await VPNInteractor.shared.disconnect()
            }
            ServicesDI.shared.networkManager.session.cancelAllRequests()
            ServicesDI.shared.profileRepository.flushData()
            
            subscriptionService.logout()
            keychain.jwtModel = nil
            authenticationinterceptor.credential = nil
        }
                
        self.state = state
    }
    
    @objc 
    private func receiveUnathorizedNotification(_ notification: Notification) {
        logout(force: false)
    }
}
