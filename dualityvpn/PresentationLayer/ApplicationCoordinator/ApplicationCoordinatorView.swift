import SwiftUI
import Combine
import PulseUI

struct ApplicationCoordinatorView: View {
    @ObservedObject var viewModel: ApplicationCoordinatorViewModel
    
    private let presentationDI = PresentationDI.shared
    
    var body: some View {
        content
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
    
    var content: some View {
        Group {
            switch viewModel.authorizationState {
            case .authorized:
                MainTabbedView(
                    dashboardViewModel: presentationDI.dashboardViewModel(),
                    presentationDI: presentationDI 
                )
            case .nonAuthorized, .firstLaunch:
                presentationDI.signIn()
            case .biometricAuthorized:
                presentationDI.biometricSignIn()
                
            }
        }
        .onShake {
            viewModel.handleShakeEvent()
        }
        .sheet(isPresented: $viewModel.isDebugPresented) {
            NavigationView {
                DebugMenuView(viewModel: .init())
            }
            .navigationViewStyle(.stack)
        }
        .sheet(isPresented: $viewModel.isPolicyFlowPresented) {
            presentationDI.policyFlowView()
        }
        .toast(manager: presentationDI.toastHandler)
    }
}
