import Foundation
import Combine
import AuthenticationServices

protocol DualityAppViewModelProtocol {
    var isMenuPresented: Bool { get set }
    var shouldForceTerminate: Bool { get set }
    
    func closeApp()
    func isReadyForTermination() -> Bool
}

final class DualityAppViewModel: DualityAppViewModelProtocol, ObservableObject {
    @Published var connectionState: ConnectionStatus = .disconnected
    @Published var isMenuPresented = false
    @Published var showCloseAlert = false
    @Published var isPaymentWindowOpen = false
    var shouldForceTerminate = false
    var statusPublisher: AnyCancellable?
    private let vpnInteractor = VPNInteractor.shared
    
    init() {
        statusPublisher = VPNInteractor.shared.connectionStatusPublisher.receive(on: DispatchQueue.main).sink { [weak self] in
            self?.connectionState = $0
        }
    }
    
    func closeApp() {
        Task { @MainActor in
            shouldForceTerminate = true
            try? await vpnInteractor.disconnect()
#if os(macOS)
            NSApp.terminate(nil)
#endif
        }
    }
    
    func isReadyForTermination() -> Bool {
        return shouldForceTerminate || connectionState == .disconnected
    }
    
}

