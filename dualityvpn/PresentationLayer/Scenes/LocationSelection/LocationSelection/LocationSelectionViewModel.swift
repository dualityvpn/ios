import Foundation
import Combine
import SwiftUI
import NetworkLayer

@MainActor
final class LocationSelectionViewModel: ObservableObject {
    @Published var rules = [UserRoutingModel]()
    @Published var locationInformationServers: [LocationInformationViewModel] = []
    @Published var showingPlansView = false
    @Published var isLockedByPremium = false
    
    private var remoteServers: [RemoteVPNServer]
    
    var selectedConnection: Connection?
    
    private let profileRepository: ProfileRepositoryProtocol
    private let routingRepository: RoutingRepository
    
    private var cancellables = [AnyCancellable]()
    private let pingerStorage = PingerStorage()
    
    init(
        profileRepository: ProfileRepositoryProtocol,
        routingRepository: RoutingRepository,
        remoteServers: [RemoteVPNServer],
        selectedConnection: Connection?
    ) {
        self.profileRepository = profileRepository
        self.routingRepository = routingRepository
        self.remoteServers = remoteServers
        self.selectedConnection = selectedConnection
        
        profileRepository.profilePublisher
            
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
            self?.updateLocations()
        }.store(in: &cancellables)
        
        routingRepository
            .currentRoutingsPublisher
            .receive(on: DispatchQueue.main)
            .assign(to: &$rules)
    }
    
    func selectedConnection(connection: Connection, isLockedByPremium: Bool = false) {
        selectedConnection = connection
        self.isLockedByPremium = isLockedByPremium
        updateLocations()
    }
    
    func showPlansView() {
        showingPlansView.toggle()
    }
    
    func updateLocations() {
        locationInformationServers = remoteServers.map {
            LocationInformationViewModel(
                connection: .remoteServer($0),
                isSelected: $0 == selectedConnection?.server,
                isLockedByPremium: $0.isPremium ? (profileRepository.profile?.isLockedByPremium ?? true) : false
            )
        }
    }
    
    func getButtonTitle() -> String {
        if isLockedByPremium {
            return Loc.SelectedServer.UpgradeButton.title
        } else {
            return Loc.Common.done
        }
    }
    
    func getButtonImage() -> Image? {
        if isLockedByPremium {
            return Asset.Images.lightningIcon.swiftUIImage
        } else {
            return nil
        }
    }
}

extension Connection {
    var server: RemoteVPNServer? {
        switch self {
        case .rule:
            return nil
        case .remoteServer(let remoteVPNServer):
            return remoteVPNServer
        }
    }
    
    var rule: UserRoutingModel? {
        switch self {
        case let .rule(userRoutingModel, _):
            return userRoutingModel
        case .remoteServer:
            return nil
        }
    }
}

extension UserProfile {
    var isLockedByPremium: Bool { !subscription.isPremium }
}

extension PingerStorage {
//    func pinger(for server: RemoteVPNServer) -> HostPinger { hostPinger(for: server.ipAddress) }
}
