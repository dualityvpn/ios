import SwiftUI
import SubscriptionService

@MainActor
struct DashboardView: View {
    @StateObject var viewModel: DashboardViewModel
    @Binding var presentSideMenu: Bool
    
    @Environment(\.scenePhase) var scenePhase
    
    var body: some View {
        content
            .navigationDestination(for: DashboardPath.self) { path in
                path.view()
            }
            .navigationDestination(isPresented: $viewModel.isPremiumScreenOpened) {
                PresentationDI.shared.subscriptionsView()
            }
            .navigationDestination(isPresented: $viewModel.isReferralScreenOpened) {
                PresentationDI.shared.referreView()
            }
            .navigationDestination(isPresented: $viewModel.routingPresented) {
                PresentationDI.shared.routingListView()
            }
            .navigationDestination(isPresented: $viewModel.locationSelectionPresented) {
                PresentationDI.shared.locationSelection(
                    remoteServers: viewModel.availableServers,
                    selectedConnection: viewModel.selectedConnection,
                    onSelect: { viewModel.serverSelected(server: $0) })
            }
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarLeading) {
                    Button {
                        withAnimation {
                            presentSideMenu.toggle()
                        }
                    } label: {
                        if presentSideMenu {
                            backButton
                        } else {
                            Image(asset: Asset.Images.burger)
                        }
                    }
                }
                if !(viewModel.profile?.subscription.isPremium ?? true) {
                    ToolbarItemGroup(placement: .navigationBarTrailing) {
                        NavigationLink(value: DashboardPath.premium) {
                            PremiumButton()
                        }
                    }
                }
            }
            .sheet(item: $viewModel.fileURL) { url in
                ActivityViewController(activityItems: [url])
            }
            .onAppear {
                viewModel.onAppear()
            }
            .onChange(of: scenePhase) { newPhase in
                viewModel.changeStateApp(state: newPhase)
            }
            .onOpenURL { url in
                switch url.absoluteString {
                case DeeplinkExecutor.Deeplink.openSubscriptions.rawValue:
                    viewModel.isPremiumScreenOpened.toggle()
                default:
                    break
                }
            }
            .gradientBackground()
            .subscriptionPaywall(service: viewModel.paywallPresentationService)
    }
    
    var content: some View {
        ZStack(alignment: .bottom) {
            DashboardStatusView(
                connectionStatus: $viewModel.connectionStatus,
                limits: $viewModel.limits,
                shouldTrafficBeVisible: $viewModel.shouldTrafficBeVisible,
                premiumPresented: $viewModel.isPremiumScreenOpened,
                referralPresented: $viewModel.isReferralScreenOpened
            )
            VStack(spacing: 0) {
                switch viewModel.selectedConnection {
                case let .rule(_, index):
                    VStack {
                        if let rule = viewModel.selectedConnection?.rule {
                            section {
                                RoutingDetailView(rule: rule, index: index, buttonTitle: Loc.Dashboard.ButtonTitle.change, style: .dark) {
                                    viewModel.showLocationSelected()
                                }
                            }
                        }
                        section {
                            NavigationLink(value: DashboardPath.routing) {
                                buttons(title: Loc.Dashboard.ButtonTitle.settings, image: Asset.Images.routing.swiftUIImage
                                )
                                
                            }
                        }
                    }
                    
                case .remoteServer, .none:
                    section {
                        VStack(spacing: 0) {
                            HStack(spacing: 0) {
                                viewModel.selectedConnection.map { connection in
                                    switch connection {
                                    case .remoteServer(let remoteServer):
                                        CountryView(country: remoteServer.country, connectedStatus: viewModel.connectionStatus.stringConnectedStatus, textColor: Asset.TextColor.white.swiftUIColor)
                                            .eraseToAnyView()
                                    case .rule(let routingRule, _):
                                        RuleNameView(rule: routingRule, ip: viewModel.ip == nil ? Loc.Common.disconnected: viewModel.ip!)
                                            .foregroundColor(Asset.TextColor.textGray.swiftUIColor)
                                            .eraseToAnyView()
                                        
                                    }
                                }
                                .overlay {
                                    if viewModel.isRequestingAvailableServers {
                                        ProgressView()
                                    }
                                }
                                .disabled(!viewModel.connectionStatus.isDisconnected)
                                Spacer()
                                OneButton(text: Loc.Dashboard.ButtonTitle.change, style: .minimizedDark) {
                                    viewModel.showLocationSelected()
                                }
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                viewModel.showLocationSelected()
                            }
                            divider
                            if viewModel.isFirstRoutingLaunch {
                                NavigationLink(value: DashboardPath.onboardRouting) {
                                    buttons(title: Loc.Routing.Routing.title, image: Asset.Images.routingIcon.swiftUIImage, tryItNow: true)
                                }
                            } else {
                                NavigationLink(value: DashboardPath.routing) {
                                    buttons(title: Loc.Routing.Routing.title, image: Asset.Images.routingIcon.swiftUIImage, tryItNow: false)
                                }
                            }
                            
                            divider
                            NavigationLink(value: DashboardPath.privacyPolicy) {
                                buttons(title: Loc.Network.title, image: Asset.Images.shieldIcon.swiftUIImage)
                            }
                            .macOSButtonModifier()
                        }
                    }
                }
                ConnectionButtonView(
                    connectionStatus: $viewModel.connectionStatus,
                    isLoading: $viewModel.isLoading,
                    isRequestingAvailableServers: $viewModel.isRequestingAvailableServers,
                    onConnect: viewModel.didTapConnect
                )
                .padding(.top)
            }
            .padding(.horizontal)
        }
    }
    
    private var backButton: some View {
        HStack(spacing:0) {
            Image(asset: Asset.Images.disclosure)
                .resizable()
                .scaledToFit()
                .rotationEffect(.degrees(180))
            OneText(text: Loc.Navigation.back, style: .openSansRegular14)
                .foregroundStyle(Asset.TextColor.white.swiftUIColor)
        }
        .frame(height: 31)
    }
    
    private func buttons(title: String,image: Image, tryItNow: Bool = false) -> some View {
        HStack {
            image
                .renderingMode(.template)
                .foregroundStyle(Asset.BackgroundColor.whitePrimary.swiftUIColor)
            OneText(text: title, style: .openSansSemiBold)
                .foregroundStyle(Asset.TextColor.white.swiftUIColor)
            Spacer()
            if tryItNow {
                OneText(text: Loc.Dashboard.ButtonTitle.tryItNow, style: .openSansSemiBold12)
                    .blueBackgroundRounded()
            }
            Image(asset: Asset.Images.chevronIcon)
                .frame(width: 24, height: 24)
                .background(Asset.BackgroundColor.whitePrimary.swiftUIColor)
                .clipShape(RoundedRectangle(cornerRadius: 28))
        }
    }
    
    private var divider: some View {
        Divider()
            .overlay { Asset.TextColor.grayNew.swiftUIColor }
            .padding(.vertical, 12)
    }
    
    private var blurBackground: some View {
        ZStack {
            Asset.BackgroundColor.glassDark.swiftUIColor
                .opacity(0.4)
            BlurView(radius: 6)
        }
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
    
    private func section<Content: View>(ViewBuilder content: () -> Content) -> some View {
        content()
            .padding()
            .background {
                blurBackground
            }
    }
    
}



struct DashboardView_Previews: PreviewProvider {
    static var previews: some View {
        DashboardView(
            viewModel: PresentationDI.shared.dashboardViewModel(),
            presentSideMenu: .constant(false)
        )
    }
}
