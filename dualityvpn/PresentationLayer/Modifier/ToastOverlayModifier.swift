import SwiftUI

struct ToastOverlayModifier: ViewModifier {
    @ObservedObject var toastManager: ToastAlertManager
    
    func body(content: Content) -> some View {
        ZStack(alignment: .top) {
            content
            VStack(spacing: 8) {
                Spacer.fixedHeight(18)
                ForEach($toastManager.toasts, id: \.id) { $toast in
                    let toastID = $toast.wrappedValue.id

                    ToastWindowView(toast: toast)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            withAnimation {
                                if let toast = toastManager.toasts.first(where: { $0.id == toastID }) {
                                    toast.accessory?.onTap()
                                    toastManager.remove(toast)
                                }
                            }
                        }
                }
                Spacer()
            }
            .frame(maxWidth: .infinity)
        }
        .animation(.bouncy(duration: 0.35), value: toastManager.toasts)
    }
}
