import SwiftUI

struct ToastWindowView: View {
    var toast: Toast
    
    @State private var dismissWorkItem: DispatchWorkItem?
    
    var body: some View {
        ToastErrorView(toast: toast)
            .onAppear {
                scheduleAutoDismiss()
            }
            .onDisappear {
                dismissWorkItem?.cancel()
            }
            .padding(.horizontal, 16)
            .transition(.move(edge: .top).combined(with: .opacity))
            .accessibilityIdentifier("toast_window_\(toast.id)")
    }
    
    private func scheduleAutoDismiss() {
        // Cancel any existing scheduled dismiss:
        dismissWorkItem?.cancel()
        
        let task = DispatchWorkItem {
            withAnimation {
                PresentationDI.shared.toastHandler.remove(toast)
            }
        }
        dismissWorkItem = task
        
        // Auto-dismiss after `toast.duration` seconds:
        DispatchQueue.main.asyncAfter(deadline: .now() + toast.duration, execute: task)
    }
}
