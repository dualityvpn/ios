import SwiftUI

struct MyAccountView: View {
    enum Option: Int, CaseIterable {
        case changeEmail
        case changrPassword
        case deleteAccout
        case restorePurchases
        
        var title: String {
            switch self {
            case .changeEmail:
                return Loc.ChangeEmail.title
            case .changrPassword:
                return Loc.Account.changePassword
            case .deleteAccout:
                return Loc.Account.deleteAccount
            case .restorePurchases:
                return Loc.Account.restorePurchases
            }
        }
        
        var image: ImageAsset {
            switch self {
            case .changeEmail:
                return Asset.Images.email
            case .changrPassword:
                return Asset.Images.password
            case .deleteAccout:
                return Asset.Images.delete
            case .restorePurchases:
                return Asset.Images.subscriptions
            }
        }
        
        @MainActor @ViewBuilder
        func view() -> some View {
            switch self {
            case .changeEmail:
                PresentationDI.shared.changeEmail()
            case .changrPassword:
                PresentationDI.shared.changePassword()
            case .deleteAccout, .restorePurchases:
                EmptyView()
            }
        }
    }
    
    @StateObject var viewModel: MyAccountViewModel
    @State var isLogoutAlertShowing = false
    @State var isChangeEmailPresented = false
    @State var isDeleteAccountPresented = false
    
    
    var body: some View {
        VStack(spacing: 0) {
            Spacer.fixedHeight(16)
            profileView
            subscriptionView
                .padding()
                .background(Asset.BackgroundColor.gray.swiftUIColor)
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .padding(.vertical)
            ForEach(Self.Option.allCases, id: \.self) { option in
                switch option {
                case .changeEmail:
                    NavigationLink(value: option) {
                        DualityRowView(
                            imageAsset: option.image,
                            title: option.title,
                            foregroundColor: .black,
                            dividerLeadingPadding: 30
                        )
                    }
                case .deleteAccout:
                    Button(action: {
                        isDeleteAccountPresented.toggle()
                    }, label: {
                        DualityRowView(
                            imageAsset: option.image,
                            title: option.title,
                            foregroundColor: .black
                        )
                    })
                case .restorePurchases:
                    Button(action: {
                        viewModel.restorePurchasesTapped()
                    }, label: {
                        DualityRowView(
                            imageAsset: option.image,
                            title: option.title,
                            foregroundColor: .black
                        )
                    })
                case .changrPassword:
                    NavigationLink(value: option) {
                        DualityRowView(
                            imageAsset: option.image,
                            title: option.title,
                            foregroundColor: .black
                        )
                    }
                }
            }.macOSButtonModifier()
            Spacer()
            OneButton(text: Loc.Account.LogoutAlert.Buttons.logout, style: .black) {
                withAnimation {
                    isLogoutAlertShowing.toggle()
                }
            }
#if os(iOS)
            .padding(.bottom, isSmallScreen() ?  16 : 0)
#elseif os(macOS)
            .padding(.bottom, 20)
#endif
        }
        .padding(.horizontal, 18)
        .navigationTitle(Loc.Account.title)
        .navigationDestination(isPresented: $viewModel.isPremiumRouting) {
            PresentationDI.shared.subscriptionsView()
        }
#if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
#endif
        .alertView(
            isShowing: $isLogoutAlertShowing,
            title: Loc.Account.LogoutAlert.title,
            buttons: [
                .cancel,
                .init(
                    title: Loc.Account.LogoutAlert.Buttons.logout,
                    style: .primary
                ) {
                    viewModel.didLogout()
                }
            ]
        )
        .alertView(
            isShowing: $isDeleteAccountPresented,
            title: Loc.Account.DeleteAlert.title,
            description: Loc.Account.DeleteAlert.description,
            buttons: [
                .cancel,
                .init(
                    title: Loc.Common.delete,
                    style: .primary,
                    onTap: { viewModel.didTapDeleteAccount() }
                )
            ]
        )
        .alertView(isShowing: $viewModel.isShowSuccessRestorePurchases, title: Loc.Account.RestoreAlert.title, buttons: [.init(title: Loc.Common.done, style: .primary, onTap: {
        })])
        .onAppear{
            viewModel.loadProfile()
        }
        .navigationDestination(for: Self.Option.self) { item in
            item.view()
        }
    }
    
    var profileView: some View {
        HStack(spacing: 14) {
            switch viewModel.userProfileData {
            case .none:
                ProgressView()
            case .some(let userProfile):
                HStack {
                    OneText(text: userProfile.email, style: .base)
                    Spacer()
                }
            }
            Spacer()
        }
    }
    
    var subscriptionView: some View {
        if let subscriptionInformation = viewModel.subscriptionType {
            return VStack(alignment: .leading, spacing: 20) {
                typeSubscription(subscriptionInformation: subscriptionInformation)
                informationSubscription(subscriptionInformation: subscriptionInformation)
            }
            .eraseToAnyView()
        } else {
            return ProgressView()
                .frame(maxWidth: .infinity)
                .eraseToAnyView()
        }
    }
    
    private func typeSubscription(subscriptionInformation: MyAccountViewModel.SubscriptionType) -> some View {
        HStack(alignment: .top, spacing: 0) {
            VStack(alignment:.leading, spacing: 0) {
                OneText(text: subscriptionInformation.typeTitle, style: .openSansSemiBold)
                    .foregroundStyle(Asset.TextColor.textPrimary.swiftUIColor)
                OneText(text: subscriptionInformation.typeDescription, style: .openSansRegular14)
                    .foregroundStyle(Asset.TextColor.grayNew.swiftUIColor)
            }
            Spacer()
            if let buttonTitle = subscriptionInformation.buttonTitle {
                OneButton(text: buttonTitle, style: .mediumBlue) {
                    viewModel.openPremiumView()
                }
                .frame(width: 99, height: 26)
            }
            
        }
    }
    
    private func informationSubscription(subscriptionInformation: MyAccountViewModel.SubscriptionType) -> some View {
        HStack {
            if let date = viewModel.getStringSubscriptionData() {
                VStack(alignment: .leading, spacing: 0) {
                    OneText(text: date, style: .openSansSemiBold)
                        .foregroundStyle(Asset.TextColor.textPrimary.swiftUIColor)
                    OneText(text: subscriptionInformation.dateDescription ?? "Error", style: .openSansRegular14)
                        .foregroundStyle(Asset.TextColor.grayNew.swiftUIColor)
                }
                Spacer()
            }
            if let networkLimits = viewModel.networkLimits, let maxUsage = networkLimits.limits.maxUsage {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 0) {
                        OneText(text: networkLimits.limits.bytesToGBString(networkLimits.limits.currentUsage), style: .bodyRegular)
                            .foregroundStyle(viewModel.getCurrentUsageColor())
                        OneText(text: "/\(networkLimits.limits.bytesToGBString(maxUsage)) \(Loc.Common.gb)", style: .bodyRegular)
                    }
                    OneText(text: Loc.Account.Subscription.Description.remaining, style: .openSansRegular14)
                        .foregroundStyle(Asset.TextColor.grayNew.swiftUIColor)
                }
            }
        }
    }
}

#Preview {
    PresentationDI.shared.myAccountView()
}

