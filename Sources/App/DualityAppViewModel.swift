import Foundation
import Combine
import AuthenticationServices
#if os(macOS)
import AppKit
#endif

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
    /// Set when the menu bar icon cannot be seen: the app then opens its own window.
    @Published var isMainWindowRequested = false
    var shouldForceTerminate = false
#if os(macOS)
    private weak var statusItem: NSStatusItem?
#endif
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

#if os(macOS)
    func statusItemCreated(_ item: NSStatusItem) {
        statusItem = item
    }

    /// The menu bar icon is hidden when the user turned it off in System Settings, or when it
    /// sits under the notch of a full menu bar. The menu then has nothing to open from, so the
    /// app shows its window and a Dock icon instead of seeming to quit.
    @MainActor
    func showWindowIfMenuBarIconHidden() {
        guard !isMenuBarIconVisible else { return }
        isMainWindowRequested = true
    }

    private var isMenuBarIconVisible: Bool {
        guard let statusItem, statusItem.isVisible, let window = statusItem.button?.window else {
            return false
        }
        return window.occlusionState.contains(.visible)
    }
#endif

}

