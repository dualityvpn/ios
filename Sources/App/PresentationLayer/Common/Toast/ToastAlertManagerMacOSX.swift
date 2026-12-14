#if os(macOS)
import AppKit
import SwiftUI

class ToastAlertManager: ObservableObject {
    @Published var toasts = [Toast]()

    private var window: NSWindow?
    
    private var mainWindow: NSWindow? {
        return NSApplication.shared.keyWindow
    }
}
#endif


