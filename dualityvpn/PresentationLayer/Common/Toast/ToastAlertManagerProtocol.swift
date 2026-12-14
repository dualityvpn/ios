import SwiftUI

protocol ToastAlertManagerProtocol: ObservableObject {
    func showAlert(error: Error)
    func showToast(_ toast: Toast)
    func remove(_ toast: Toast)
}
