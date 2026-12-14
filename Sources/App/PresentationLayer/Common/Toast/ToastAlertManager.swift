import SwiftUI

#if os(iOS)
import UIKit

class ToastAlertManager {
    @Published var toasts = [Toast]()
    
}
#endif

extension ToastAlertManager: ToastAlertManagerProtocol {
    @MainActor
    func showAlert(error: Error) {
        switch error {
        case let errorModel as ErrorModel:
            // Use centralized error action handler
            let handler = ErrorActionHandler()
            handler.handle(error: errorModel)

            // Only show toast for errors without special handling
            if !errorModel.requiresSpecialHandling {
                showToast(Toast(message: error.localizedDescription))
            }
        case let error as NetworkError:
            showToast(Toast(message: error.localizedDescription))
        default:
            showToast(Toast(message: error.localizedDescription))
        }
    }
    
    @MainActor
    func showAlert(text: String) {
        showToast(Toast(message: text))
    }
    
    @MainActor
    func showToast(_ toast: Toast) {
        if !toasts.contains(where: { $0.message == toast.message} ) {
            withAnimation {
                toasts.append(toast)
            }
        }
    }
    
    func remove(_ toast: Toast) {
        toasts.removeAll { $0.id == toast.id }
    }
}
