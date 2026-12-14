import SwiftUI
import Foundation

extension SideMenuRowType {
    var action: (() -> Void)? {
        switch self {
        case .account, .settings, .routerSetup, .referral, .refund:
            return nil
        case .exit:
#if os(macOS)
            return { NSApplication.shared.terminate(nil) }
#elseif os(iOS)
            return nil
#endif 
        }
    }
    
    @ViewBuilder @MainActor
    func view() -> some View {
        switch self {
        case .account:
            PresentationDI.shared.myAccountView()
        case .settings:
            PresentationDI.shared.userSettings()
        case .routerSetup:
            PresentationDI.shared.routerSetupView()
        case .referral:
            PresentationDI.shared.referreView()
        case .refund:
            RefundView()
        case .exit:
            EmptyView()
        }
    }
}



@MainActor
struct MainTabbedView: View {
    @State private var navigationPath = NavigationPath()

    @State var presentSideMenu = false
    @State var selectedSideMenuTab = 0

    @State private var isOptionPresented = false
    @State private var item: SideMenuRowType = .account

    @Environment(\.scenePhase) private var scenePhase

    @StateObject var dashboardViewModel: DashboardViewModel
    let presentationDI: PresentationDI

    var body: some View {
        NavigationStack(path: $navigationPath) {
            ZStack(alignment: .top) {
                dashboardView
                sideMenuView
#if os(macOS)
                burgerMenu
#endif
            }
        }
        .onChange(of: scenePhase) { newPhase in
            guard newPhase == .active else { return }
            Task {
                try? await ServicesDI.shared.profileRepository.updateProfile()
                try? await ServicesDI.shared.profileRepository.updateLimits()
            }
        }
#if os(iOS)
        .navigationBarHidden(true)
        .navigationViewStyle(StackNavigationViewStyle())
#endif
    }
    
    var dashboardView: some View {
        DashboardView(
            viewModel: dashboardViewModel,
            presentSideMenu: $presentSideMenu
        )
    }
    
    var sideMenuView: some View {
        SideMenu(
            isShowing: $presentSideMenu,
            content: AnyView(
                SideMenuView(
                    selectedSideMenuTab: $selectedSideMenuTab,
                    presentSideMenu: $presentSideMenu,
                    onLogoTap: {
                        
                    }, onPremiumTap: {
                        dashboardViewModel.didTapPremium()
                        presentSideMenu.toggle()
                    }
                )
            )
        )
    }
    
    var burgerMenu: some View {
        HStack {
            Button {
                withAnimation {
                    presentSideMenu.toggle()
                }
            } label: {
                presentSideMenu
                ? Image(asset: Asset.Images.back)
                : Image(asset: Asset.Images.burger)
            }
            .buttonStyle(.plain)
            .zIndex(1)
            
            Spacer()
        }
        .padding(.top, 10)
        .ignoresSafeArea()
        .padding(.horizontal)
    }
}
