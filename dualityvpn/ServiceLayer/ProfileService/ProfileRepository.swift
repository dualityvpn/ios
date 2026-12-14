import Foundation
import UserDefaults
import SubscriptionService
import Combine

protocol ProfileRepositoryProtocol {
    var profile: UserProfile? { get }

    var profilePublisher: Published<UserProfile?>.Publisher { get }
    var networkLimitsPublisher: Published<NetworkLimits?>.Publisher { get }

    func updateProfile() async throws
    func updateLimits() async throws
    func deleteAccount() async throws
}

final class ProfileRepository: ProfileRepositoryProtocol {
    var profilePublisher: Published<UserProfile?>.Publisher { $profile }
    var networkLimitsPublisher: Published<NetworkLimits?>.Publisher { $networkLimits }
    
    @Published var profile: UserProfile?
    @Published var networkLimits: NetworkLimits?
        
    let subscriptionService: SubscriptionService
    let profileService: ProfileServiceProtocol
    
    var cancellables = [AnyCancellable]()
    
    init(
        profileService: ProfileServiceProtocol,
        subscriptionService: SubscriptionService
    ) {
        self.profileService = profileService
        self.subscriptionService = subscriptionService
        profile = GlobalUserDefaults.userProfileStorage.wrappedValue

        subscriptionService.$subscriptionProfile
            .removeDuplicates()
            .debounce(for: .seconds(3), scheduler: RunLoop.main)
            .sink { [weak self] subscriptionProfile in
                Task {
                    try await self?.updateProfile()
                    try await self?.updateLimits()
                }

            }.store(in: &cancellables)
    }
    
    @MainActor
    func updateProfile() async throws {
        let profile = try await profileService.getProfile()
        self.profile = profile
        print(profile)
        GlobalUserDefaults.userProfileStorage.wrappedValue = profile
    }
    
    func flushData() {
        profile = nil
        GlobalUserDefaults.userProfileStorage.wrappedValue = nil
    }
    
    func updateLimits() async throws {
        networkLimits = try await profileService.getLimits()
    }

    func deleteAccount() async throws {
        try await profileService.deleteAccount()
    }
}
