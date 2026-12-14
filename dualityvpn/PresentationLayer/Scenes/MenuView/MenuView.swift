import SwiftUI

enum SideMenuRowType: Int, CaseIterable{
    case account
    case settings
    case routerSetup
    case refund
    case referral
    case exit
    
    enum Style {
        case `default`
        case destructive
    }
    
    var title: String {
        switch self {
        case .account:
            return Loc.Account.title
        case .settings:
            return Loc.Settings.title
        case .routerSetup:
            return Loc.Router.title
        case .referral:
            return "Referral"
        case .refund:
            return "Refund"
        case .exit:
            return Loc.Menu.exit
        }
    }
    
    var style: Style {
        switch self {
        case .exit:
            return .destructive
        default:
            return .default
        }
    }
    
    var iconAsset: ImageAsset {
        switch self {
        case .account:
            return Asset.Images.account
        case .settings:
            return Asset.Images.settings
        case .routerSetup:
            return Asset.Images.routing
        case .referral, .refund:
            return Asset.Images.faq
        case .exit:
            return Asset.Images.exitIcon
        }
    }
    
    static var menuItems: [SideMenuRowType] {
#if os(iOS)
        if ServicesDI.shared.profileRepository.profile?.isDeveloper ?? false {
            return [.account, .settings, .routerSetup]
        }
        return [.account, .settings, .routerSetup]
#elseif os(macOS)
        if ServicesDI.shared.profileRepository.profile?.isDeveloper ?? false {
            return [.account, .settings, .routerSetup]
        }
        return [.account, .settings, .routerSetup]
#endif
    }
    
    /// The row carries the "New" badge.
    var isNew: Bool {
        self == .routerSetup
    }
    
    static var developer: [SideMenuRowType] {
        return [.refund, .referral]
    }
}

struct SideMenuView: View {
    enum Constants {
        static let width: CGFloat = 270
    }
    
    @Binding var selectedSideMenuTab: Int
    @Binding var presentSideMenu: Bool
    let onLogoTap: () -> Void
    let onPremiumTap: () -> Void
    
    var body: some View {
        HStack {
            ZStack {
                Asset.BackgroundColor.glassDark.swiftUIColor
                    .opacity(0.8)
                BlurView(radius: 10)
                VStack(alignment: .leading, spacing: 0) {
#if os(iOS)
                    Spacer.fixedHeight(isSmallScreen() ? 50 : 56)
#endif
                    menuItems
                        .padding(.horizontal, 24)
                    Spacer.fixedHeight(35)
                    referrButton
                    if ServicesDI.shared.profileRepository.profile?.isDeveloper ?? false {
                        Spacer.fixedHeight(76)
                        VStack(alignment: .leading, spacing: 16) {
                            OneText(text: "Under construction", style: .header)
                                .foregroundStyle(Asset.TextColor.yellowWarning.swiftUIColor)
                            developerItems
                        }
                        .padding(.horizontal, 16)
                    } else {
                        Image(asset: Asset.Images.menuBackground)
                            .resizable()
                    }
                }
                .padding(.top, 44+16)
            }
            .frame(width: Constants.width)
            Spacer()
        }
        .background(.clear)
        .navigationDestination(for: SideMenuRowType.self) { item in
            item.view()
        }
    }
    
    var menuItems: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(SideMenuRowType.menuItems, id: \.self){ row in
                item(for: row)
                if row.style == .destructive {
                    Spacer.fixedHeight(10)
                }
            }
        }
    }
    
    var developerItems: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(SideMenuRowType.developer, id: \.self){ row in
                item(for: row)
                if row.style == .destructive {
                    Spacer.fixedHeight(10)
                }
            }
        }
    }
    
    var referrButton: some View {
            NavigationLink(value: SideMenuRowType.referral) {
                OneText(text: Loc.Referral.title, style: .openSansSemiBold)
                    .foregroundStyle(Asset.TextColor.white.swiftUIColor)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .background(Asset.BackgroundColor.blackPrimary.swiftUIColor)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .padding(.horizontal, 24)
        }
            .macOSButtonModifier()
    }
    
    @ViewBuilder
    func item(for row: SideMenuRowType) -> some View {
        switch row.style {
        case .default:
            NavigationLink(value: row) {
                DualityRowView(
                    imageAsset: row.iconAsset,
                    title: row.title,
                    foregroundColor: row.style == .default ? Asset.TextColor.white.swiftUIColor : Asset.TextColor.red.swiftUIColor,
                    isNew: row.isNew
                )
            }.buttonStyle(.plain)
        case .destructive:
            Button {
                row.action?()
            } label: {
                DualityRowView(
                    imageAsset: row.iconAsset,
                    title: row.title,
                    foregroundColor: row.style == .default ? Asset.TextColor.white.swiftUIColor : Asset.TextColor.red.swiftUIColor,
                    isDisclosureHidden: true
                )
            }.buttonStyle(.plain)
        }
    }
    
    var backButton: some View {
        Button {
            presentSideMenu.toggle()
        } label: {
            Image(asset: Asset.Images.back)
        }
    }
}

#Preview {
    SideMenuView(
        selectedSideMenuTab: .constant(0),
        presentSideMenu: .constant(false),
        onLogoTap: {
            
        }, onPremiumTap: {
            
        }
    )
}


