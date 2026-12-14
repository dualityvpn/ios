import SwiftUI
import StoreKit

struct UserSettingsView: View {
    @ObservedObject var viewModel: UserSettingsViewModel
    @Environment(\.requestReview) private var requestReview
    
    var body: some View {
        ZStack {
            ScrollView {
                content
                    .padding(.horizontal, 16)
            }
            .navigationTitle(Loc.Settings.title)
#if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
#endif
            VStack {
                Spacer()
                AppInformationView()
            }.padding()
        }
    }
    
    var content: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer.fixedHeight(16)
            OneText(text: Loc.Settings.profileSection, style: .openSansSemiBold21)
            Spacer.fixedHeight(16)
            profileSettingsView
            Spacer.fixedHeight(32)
            OneText(text: Loc.Settings.aboutSection, style: .openSansSemiBold21)
            Spacer.fixedHeight(16)
            aboutView
            Spacer()
        }
        .navigationDestination(for: ProfileSettingsSectionOption.self) { path in
            path.view()
        }
        .navigationDestination(for: AboutSectionOption.self) { path in
            path.view()
        }
    }
    
    var profileSettingsView: some View {
        VStack(spacing: 0) {
            ForEach(ProfileSettingsSectionOption.allCases, id: \.self) { option in
                NavigationLink(value: option) {
                    DualityRowView(
                        imageAsset: option.image,
                        title: option.title,
                        foregroundColor: .black,
                        dividerLeadingPadding: 30,
                        isNew: option.isNew
                    )
                }
            }
        }
        .macOSButtonModifier()
    }
    
    var aboutView: some View {
        VStack(spacing: 0) {
            ForEach(AboutSectionOption.allCases, id: \.self) { option in
                switch option {
                case .privacyPolicy, .termsOfService:
                    NavigationLink(value: option) {
                        DualityRowView(
                            imageAsset: option.image,
                            title: option.title,
                            foregroundColor: .black,
                            dividerLeadingPadding: 30
                        )
                    }
                case .rateUs:
                    Button(action: {
                        requestReview()
                    }, label: {
                        DualityRowView(
                            imageAsset: option.image,
                            title: option.title,
                            foregroundColor: .black,
                            dividerLeadingPadding: 30
                        )
                    })
                }
            }
        }
        .macOSButtonModifier()
    }
}

struct UserSettingsView_Previews: PreviewProvider {
    static var previews: some View {
        UserSettingsView(viewModel: .init())
    }
}


private enum ProfileSettingsSectionOption: Int, CaseIterable {
    case language
    case subscriptions
    case enterCode
    case notifications
    case selectedServer
    case network
    case routing
    
    var title: String {
        switch self {
        case .language:
            return Loc.ChangeLanguage.title
        case .subscriptions:
            return Loc.Settings.subscriptions
        case .enterCode:
            return Loc.Code.title
        case .notifications:
            return Loc.Settings.notifications
        case .selectedServer:
            return Loc.Settings.selectServer
        case .network:
            return Loc.Network.title
        case .routing:
            return Loc.Routing.Routing.title
        }
    }
    
    var image: ImageAsset {
        switch self {
        case .language:
            return Asset.Images.email
        case .subscriptions:
            return Asset.Images.subscriptions
        case .enterCode:
            return Asset.Images.plusIcon
        case .notifications:
            return Asset.Images.notifications
        case .selectedServer:
            return Asset.Images.selectServer
        case .network:
            return Asset.Images.network
        case .routing:
            return Asset.Images.routing
        }
    }
    
    var isNew: Bool {
        switch self {
        case .routing:
            return true
        default:
            return false
        }
    }
    
    @ViewBuilder @MainActor
    func view() -> some View {
        switch self {
        case .language:
            PresentationDI.shared.languageSelectionView()
        case .network:
            PresentationDI.shared.networkPrivacyView()
        case .subscriptions:
            PresentationDI.shared.subscriptionsView()
        case .enterCode:
            PresentationDI.shared.enterCodeView()
        case .notifications:
            PresentationDI.shared.notificationView()
        case .selectedServer:
            PresentationDI.shared.locationSelection(remoteServers: ServicesDI.shared.serverRepository.servers, selectedConnection: GlobalUserDefaults.selectedConnection.wrappedValue) { connection in
                GlobalUserDefaults.selectedConnection.wrappedValue = connection
            }
        case .routing:
            PresentationDI.shared.routingListView()
        }
    }
}

private enum AboutSectionOption: Int, CaseIterable {
    case privacyPolicy
    case termsOfService
    case rateUs
    
    var title: String {
        switch self {
        case .privacyPolicy:
            return Loc.Settings.privacyPolicy
        case .termsOfService:
            return Loc.Settings.termsOfService
        case .rateUs:
            return Loc.Settings.rateUs
        }
    }
    
    var image: ImageAsset {
        switch self {
        case .privacyPolicy:
            return Asset.Images.privacyPolicy
        case .termsOfService:
            return Asset.Images.termsOfService
        case .rateUs:
            return Asset.Images.star
        }
    }
    
    @ViewBuilder @MainActor
    func view() -> some View {
        switch self {
        case .termsOfService:
            WebView(url: ServicesDI.shared.legalLinks.termsAndConditionsURL)
        case .privacyPolicy:
            WebView(url: ServicesDI.shared.legalLinks.privacyPolicyURL)
        case .rateUs:
            EmptyView()
        }
    }
}
