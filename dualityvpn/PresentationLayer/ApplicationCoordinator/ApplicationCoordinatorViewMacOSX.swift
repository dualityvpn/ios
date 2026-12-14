import SwiftUI
import Combine
import PulseUI

struct ApplicationCoordinatorView: View {
    @ObservedObject var viewModel: ApplicationCoordinatorViewModel
    
    @State var isDebugPresented = false
    private let presentationDI = PresentationDI.shared
        
    var body: some View {
        
        VStack(spacing: 0) {
            closeButton
            content
                .toast(manager: presentationDI.toastHandler)
                .alertView(
                    isShowing: $viewModel.forceUpdateAppPresented,
                    title: Loc.ClientVersion.Alert.title,
                    buttons: [
                        .init(
                            title: Loc.Common.update,
                            style: .primary,
                            onTap: { viewModel.openAppStore() }
                        ),
                    ],
                    needCloseOnTap: false
                )
        }
        .onAppear {
            NSApp.activate(ignoringOtherApps: true)
        }
        .onDisappear {
//            NSApp.deactivate()
        }
    }
    
    var closeButton: some View {
        HStack(alignment: .center, spacing: 4) {
            Button {
                NSApplication.shared.terminate(nil)
            } label: {
                Asset.Images.closeApp.swiftUIImage
            }
            .macOSButtonModifier()
            OneText(text: "Quit", style: .spacemonoBold12)
            Spacer()
        }
        .padding(.horizontal, 16)
        .frame(height: 18)
        .background(Asset.BackgroundColor.backgroundPrimary.swiftUIColor.opacity(0.75))
    }
    
    var content: some View {
        Group {
            if viewModel.isPolicyFlowPresented {
                presentationDI.policyFlowView()
            } else {
                switch viewModel.authorizationState {
                case .authorized:
                    presentationDI.mainTabView()
                case .nonAuthorized, .firstLaunch:
                    presentationDI.signIn()
                case .biometricAuthorized:
                    presentationDI.biometricSignIn()
                }
            }
        }
        .background(Asset.BackgroundColor.backgroundPrimary.swiftUIColor.opacity(0.99))
    }
}
