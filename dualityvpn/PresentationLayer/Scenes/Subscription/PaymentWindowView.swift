import SwiftUI

struct PaymentWindowView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        PresentationDI.shared.subscriptionsView()
            .frame(width: 600, height: 700)
            .onAppear {
                // Ensure we're in regular activation policy for proper window hierarchy
                NSApp.setActivationPolicy(.regular)
                // Activate app and bring window to front
                NSApp.activate(ignoringOtherApps: true)

                // Find the payment window and make it key
                DispatchQueue.main.async {
                    if let window = NSApp.windows.first(where: { $0.title == "Payment" }) {
                        window.makeKeyAndOrderFront(nil)
                    }
                }
            }
            .onDisappear {
                // Only return to accessory mode when window closes
                NSApp.setActivationPolicy(.accessory)
                // Restore MenuBarExtra visibility
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    ServicesDI.shared.dualityAppViewModel.isMenuPresented = true
                }
            }
    }
}
