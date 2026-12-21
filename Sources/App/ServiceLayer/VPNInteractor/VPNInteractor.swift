import Combine
import Foundation
import NetworkLayer
import UserDefaults

/// Whether the connection check through a tunnel that came up passed
enum TunnelVerification {
    case verified
    case unverified
}

enum StateApp {
    case active
    case background
    case inactive
}

final class VPNInteractor: ObservableObject {
    static let shared = VPNInteractor()
    private lazy var leaf = VPNManager()
    
    @Published var stateApp : StateApp = .active
    @Published var connectionStatus: ConnectionStatus = .disconnected
    private let clientService: ClientServiceProtocol
    private var cancellables = [AnyCancellable]()
    private var stateAppPublisher: AnyPublisher<StateApp, Never> { $stateApp.eraseToAnyPublisher() }
    
    var isConnectingByMethod: ThreadSafeBool = .init(false)
    init(clientService: ClientServiceProtocol = ServicesDI.shared.clientService) {
        self.clientService = clientService
        
        subscribeForConnectionStatus()
    }
    
    private func subscribeForConnectionStatus() {
        leaf
            .connectionStatusPublisher
            .removeDuplicates()
            .sink { [weak self] status in
                guard let self else { return }
                switch status  {
                case .connected:
                    if isConnectingByMethod.get() {
                        break
                    } else {
                        connectionStatus = status
                    }
                default: connectionStatus = status
                }
            }.store(in: &cancellables)
    }
}

extension VPNInteractor: VPNService {
 
    
    var connectionStatusPublisher: AnyPublisher<ConnectionStatus, Never> { $connectionStatus.eraseToAnyPublisher() }
    var currentVPNService: VPNService { leaf }
    
    
    func connect(config: ConfigWithOutbound, fromShortCut: Bool) async throws {
        try await connectVerifying(config: config, fromShortCut: fromShortCut)
    }

    /// Connects with `config` and reports whether the connection check through the tunnel passed.
    /// A tunnel whose check failed stays up: the caller decides whether to keep it.
    @discardableResult
    func connectVerifying(config: ConfigWithOutbound, fromShortCut: Bool) async throws -> TunnelVerification {
        isConnectingByMethod.set(true)
        let isVerified = ThreadSafeBool(false)
        try await currentVPNService.connect(config: config, fromShortCut: fromShortCut)
        
        do {
            try await waitUntilOneOfTasksFinishedWithTimer(timeInterval: 30) { [weak self] in
                guard let self else { return }
                try await waitForManagerConnectionStatusConnected()
                
                try Task.checkCancellation()
                
                do {
                    try await clientService.touch(configId: config.configId, retry: .timeout(5))
                } catch {
                    if let configId = config.configId {
                        try? await clientService.sendReport(report: .init(platform: Platform.current, description: "timeout from touch request", configId: configId))
                    }
                    return
                }
                isVerified.set(true)
                connectionStatus = .connected(.init(connectedDate: .now))
            } task2: { [weak self] in
                guard let self else { return }
                for await status in stateAppPublisher.values {
                    switch status {
                    case .active, .inactive:
                        try Task.checkCancellation()
                    case .background:
                        if !fromShortCut {
                            throw TCPConnectionError.inactiveApp
                        }
                    }
                }
            }
        } catch {
            try await leaf.disconnect()
            connectionStatus = .disconnected
            
            switch error {
            case is CancellationError:
                throw VPNManagerError.explicitlyCancelled
            default:
                throw error
            }
        }
        
        isConnectingByMethod.set(false)
        return isVerified.get() ? .verified : .unverified
    }
    
    func disconnect() async throws {
        try await currentVPNService.disconnect()
    }

    func applyKillSwitchSetting() async throws {
        try await currentVPNService.applyKillSwitchSetting()
    }
    
    private func waitForManagerConnectionStatusConnected() async throws {
        for await status in currentVPNService.connectionStatusPublisher.values {
            switch status {
            case .connected:
                return
            default:
                try Task.checkCancellation()
            }
        }
    }
}



private func waitUntilOneOfTasksFinishedWithTimer(
    timeInterval: TimeInterval,
    task1: @escaping () async throws -> Void,
    task2: @escaping () async throws -> Void
) async throws {
    try await waitUntilOneOfTasksFinished(
        task1: task1,
        task2: task2,
        task3: {
            try await Task.sleep(nanoseconds: UInt64(timeInterval * 1_000_000_000))
            throw TCPConnectionError.timeout
        }
    )
}

private func waitUntilOneOfTasksFinished(
    task1: @escaping () async throws -> Void,
    task2: @escaping () async throws -> Void,
    task3: @escaping () async throws -> Void
) async throws {
    try await withThrowingTaskGroup(of: Void.self) { group in
        group.addTask { try await task1() }
        group.addTask { try await task2() }
        group.addTask { try await task3() }
        
        do {
            try await group.next()
            try Task.checkCancellation()
        } catch {
            group.cancelAll()
            throw error
        }
        group.cancelAll()
    }
}



class ThreadSafeBool {
    private var value: Bool
    private let queue = DispatchQueue(label: "com.yourapp.threadSafeBool", attributes: .concurrent)
    
    init(_ initialValue: Bool) {
        self.value = initialValue
    }
    
    func get() -> Bool {
        var result: Bool = false
        queue.sync {
            result = self.value
        }
        return result
    }
    
    func set(_ newValue: Bool) {
        queue.async(flags: .barrier) {
            self.value = newValue
        }
    }
    
    func toggle() {
        queue.async(flags: .barrier) {
            self.value.toggle()
        }
    }
}
