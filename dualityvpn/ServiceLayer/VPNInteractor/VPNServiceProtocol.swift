import Foundation
import Combine

enum ConnectionStatus: Equatable {
    struct Info: Equatable {
        let connectedDate: Date
    }
    
    case disconnected
    case connecting
    case connected(Info)
    
    var isConnected: Bool {
        switch self {
        case .disconnected, .connecting:
            return false
        case .connected:
            return true
        }
    }
    
    var stringConnectedStatus: String {
        switch self {
        case .disconnected:
            Loc.Common.disconnected
        case .connecting:
            Loc.Dashboard.ButtonTitle.connecting
        case .connected:
            Loc.Common.connected
        }
    }
    
    var isDisconnected: Bool {
        switch self {
        case .disconnected:
            return true
        case .connecting, .connected:
            return false
        }
    }
}

protocol VPNService {
    var connectionStatusPublisher: AnyPublisher<ConnectionStatus, Never> { get }
    
    var connectionStatus: ConnectionStatus { get }
    
    func connect(config: ConfigWithOutbound, fromShortCut: Bool) async throws
    
    func disconnect() async throws

    func applyKillSwitchSetting() async throws
}
