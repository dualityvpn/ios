import SwiftUI
import Foundation
import Combine
import UserDefaults
import CoreLayer

@MainActor
final class ApplicationCoordinatorViewModel: ObservableObject {
    @Published var authorizationState: AuthorizationState = .nonAuthorized
    @Published var profile: UserProfile?

    @Published var isDebugPresented = false
    @Published var forceUpdateAppPresented = false
    @Published var isPolicyFlowPresented = false
    
    private let authorizationRepository: AuthorizationRepositoryProtocol
    private let appStoreLink: Result<AppStoreLink, Error>
    
    private var cancellables = [AnyCancellable]()
    
    init(
        authorizationRepository: AuthorizationRepositoryProtocol,
        profileRepository: ProfileRepositoryProtocol,
        clientRepository: ClientRepositoryProtocol,
        appStoreLink: Result<AppStoreLink, Error>
    ) {
        self.authorizationRepository = authorizationRepository
        self.appStoreLink = appStoreLink
        if GlobalUserDefaults.ifFirstLaunch.wrappedValue {
            authorizationState = .firstLaunch
        } else {
            self.authorizationState = authorizationRepository.state
        }
        
        profileRepository.profilePublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] currentProfile in self?.profile = currentProfile}
            .store(in: &cancellables)
        
        authorizationRepository.statePublisher
            .removeDuplicates()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in self?.authorizationState = $0 }
            .store(in: &cancellables)
        
        clientRepository.versionPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] versions in
                self?.checkAppVersion(supportedVersion: versions?.supportedVersion)
            }
            .store(in: &cancellables)

        NotificationCenter.default.publisher(for: .showPolicyAcceptance)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.showPolicyFlow()
            }
            .store(in: &cancellables)

        NotificationCenter.default.publisher(for: .hidePolicyAcceptance)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.hidePolicyFlow()
            }
            .store(in: &cancellables)
    }
    
    func handleShakeEvent() {
        if BuildConfig.isDebug || (profile?.isDeveloper ?? false) {
            isDebugPresented.toggle()
        }
    }
    
    func openAppStore() {
        let url: URL
        do {
            url = try appStoreLink.get().url
        } catch {
            logNonFatal("App Store page cannot be opened", info: ["error": "\(error)"])
            return
        }

        #if os(macOS)
        NSWorkspace.shared.open(url)
        #else
        UIApplication.shared.open(url)
        #endif

    }

    func showPolicyFlow() {
        isPolicyFlowPresented = true
    }

    func hidePolicyFlow() {
        isPolicyFlowPresented = false
    }
    
    private func checkAppVersion(supportedVersion: String?) {
        guard let appVersion = Bundle.main.releaseVersionNumber, let supportedVersion else { return }
        
        if appVersion.compare(supportedVersion, options: .numeric) == .orderedAscending {
            forceUpdateAppPresented = true
        } else {
            forceUpdateAppPresented = false
        }
    }
}
