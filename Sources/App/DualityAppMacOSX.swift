import SwiftUI
import Foundation
import UserNotifications
import CoreLayer
import SystemExtensions
import AppKit
import Combine
import MenuBarExtraAccess
import Logger

enum Window: String, Identifiable {
    case main
    case debug
    case payment

    var id: String { self.rawValue }
}

@main
struct DualityApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @Environment(\.openWindow) var openWindow
    
    @ObservedObject var viewModel: DualityAppViewModel
    
    init() {
        // The logger store is created on first use and waits for the main thread. A request
        // that fails while ServicesDI starts would create it from a network thread while the
        // main thread waits for that same creation, and launch would hang with no menu bar icon.
        _ = AssertionLogger.shared
        viewModel = ServicesDI.shared.dualityAppViewModel
        appDelegate.dualityAppViewModel = viewModel
    }
    
    var body: some Scene {
        MenuBarExtra {
            PresentationDI.shared
                .applicationCoordinatorView()
                .introspectMenuBarExtraWindow { window in
                    window.makeKey()
                    window.hidesOnDeactivate = false
                    window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
                }
            .frame(width: 385, height: 800)
            .onAppear {
                NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
                    didHandleEvent(event: event)
                    return event
                }
            }
            .alertView(isShowing: $viewModel.showCloseAlert, title: Loc.WindowAction.Close.title, buttons: [OneAlertButtonModel(title: Loc.WindowAction.Close.YesButton.title, style: .cancel, onTap: {
                    viewModel.closeApp()
            }), OneAlertButtonModel(title: Loc.WindowAction.Close.NoButton.title, style: .cancel, onTap: {
                DispatchQueue.main.async {
                    viewModel.showCloseAlert = false
                }
            })])
        } label: {
            Group {
                let image: NSImage = {
                    let ratio = $0.size.height / $0.size.width
                    $0.size.height = 24
                    $0.size.width = 24 / ratio
                    return $0
                }(viewModel.connectionState.isConnected ? Asset.Images.statusConnected.image : Asset.Images.statusDisconnected.image)
                Image(nsImage: image)
            }.onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(500)) {
                    viewModel.isMenuPresented.toggle()
                }
            }
        }
        // MenuBarExtraAccess 1.3 requires its modifier to come first.
        .menuBarExtraAccess(isPresented: $viewModel.isMenuPresented) { statusItem in
            viewModel.statusItemCreated(statusItem)
        }
        .menuBarExtraStyle(.window)
        .onChange(of: viewModel.isMainWindowRequested) { isRequested in
            guard isRequested else { return }
            NSApp.setActivationPolicy(.regular)
            NSApp.activate(ignoringOtherApps: true)
            openWindow.callAsFunction(id: Window.main.id, value: Window.main.id)
            viewModel.isMainWindowRequested = false
        }
        .onChange(of: viewModel.isPaymentWindowOpen) { newValue in
            // Check if payment window already exists
            if let paymentWindow = NSApp.windows.first(where: { $0.title == "Payment" }) {
                // Window already initialized - bring it to front and make it key
                NSApp.setActivationPolicy(.regular)
                NSApp.activate(ignoringOtherApps: true)
                paymentWindow.makeKeyAndOrderFront(nil)
            } else {
                // Window doesn't exist - open a new one
                NSApp.setActivationPolicy(.regular)
                openWindow.callAsFunction(id: Window.payment.id, value: Window.payment.id)
            }
        }

        WindowGroup("Duality VPN", uniqueWindow: Window.main) {
            PresentationDI.shared
                .applicationCoordinatorView()
                .frame(width: 385, height: 800)
        }
        .windowResizability(.contentSize)

        WindowGroup("Debug", uniqueWindow: Window.debug) {
            PresentationDI.shared.debugView()
                .frame(width: 900, height: 667)
        }

        WindowGroup("Payment", uniqueWindow: Window.payment) {
            PaymentWindowView()
        }
    }

    private func didHandleEvent(event: NSEvent) {
        if event.isCommandControlZ {
            openWindow.callAsFunction(id: Window.debug.id, value: Window.debug.id)
        }
    }
}


extension NSEvent {
    /// 6 is the key code of the Z key in any keyboard layout
    var isCommandControlZ: Bool {
        keyCode == 6 && modifierFlags.contains([.command, .control])
    }
}
