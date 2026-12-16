import SwiftUI
import AppsFlyerLib
import SubscriptionService
#if os(iOS)
import UIKit
#else
import AppKit
#endif

enum Traffic {
    case size(size: String)
    case premium(duration: String)
}

struct ReferralView: View {
    @StateObject private var viewModel: ReferralViewModel

    init(viewModel: ReferralViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                OneText(text: Loc.Referral.title, style: .headerXLSemiBold)
                    .foregroundStyle(Asset.TextColor.white.swiftUIColor)
                #if os(macOS)
                    .padding(.top)
                #endif
                OneText(text: Loc.Referral.subtitle, style: .bodyRegular)
                    .foregroundStyle(Asset.TextColor.white.swiftUIColor)
                    .multilineTextAlignment(.center)
                recommend
                    .padding(.top, 4)
                Spacer.fixedHeight(40)
                share
                Spacer.fixedHeight(40)
                youInvated
                Spacer()
                #if os(macOS)
                Spacer.fixedHeight(20)
                    .padding(.bottom)
                #endif
            }
            .padding(.horizontal)
        }
        .gradientBackground(image: Asset.Images.referralBackground.swiftUIImage)
#if os(iOS)
.whiteBackButton()
        #else
.navigationTitle(Loc.Referral.title)
#endif
        .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
            Button("OK", role: .cancel) {
                viewModel.errorMessage = nil
            }
        } message: {
            if let error = viewModel.errorMessage {
                Text(error)
            }
        }
        .overlay {
            if viewModel.isLoading {
                ProgressView()
                    .scaleEffect(1.5)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.black.opacity(0.3))
            }
        }
        #if os(iOS)
        .sheet(isPresented: $viewModel.showQRSheet) {
            if let url = viewModel.qrCodeURL, let userID = viewModel.userID {
                QRCodeBottomSheet(url: url, userID: userID)
            }
        }
        #else
        .overlay {
            if viewModel.showQRSheet {
                if let url = viewModel.qrCodeURL, let userID = viewModel.userID {
                    QRCodeBottomSheet(url: url, userID: userID)
                }
            }
        }
        #endif
        .task {
            await viewModel.fetchInvitedUsers()
        }
    }
    
    private var recommend: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 0) {
                OneText(text: Loc.Referral.Free.title, style: .openSansSemiBold)
                    .foregroundStyle(Asset.TextColor.white.swiftUIColor)
                Spacer()
                OneText(text: Loc.Referral.Free.month, style: .openSansSemiBold12)
                    .foregroundStyle(Asset.TextColor.white.swiftUIColor)
                    .frame(height: 27)
                    .padding(.horizontal, 12)
                    .background(Asset.BackgroundColor.blueNew.swiftUIColor)
                    .clipShape(RoundedRectangle(cornerRadius: 30))
            }
            OneText(text: Loc.Referral.rules, style: .openSansRegular14)
                .foregroundStyle(Asset.TextColor.white.swiftUIColor)
            
        }
        .padding()
        .background(Asset.TextColor.grayNew.swiftUIColor)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
    
    private var share: some View {
        VStack(alignment: .leading) {
            OneText(text: Loc.Referral.Share.title, style: .openSansSemiBold)
                .foregroundStyle(Asset.TextColor.white.swiftUIColor)
            HStack {
                OneButton(text: Loc.Referral.Share.shareLink, image: Asset.Images.linkIcon.swiftUIImage, style: .black) {
                    viewModel.shareLink()
                }
                OneButton(text: Loc.Referral.Share.shareQR, image: Asset.Images.qrIcon.swiftUIImage, style: .black) {
                    viewModel.showQRCode()
                }
            }
        }
        .frame(height: 56)
    }
    
    private var youInvated: some View {
        VStack(alignment: .leading, spacing: 12) {
            OneText(text: Loc.Referral.Invited.title, style: .openSansSemiBold)
                .foregroundStyle(Asset.TextColor.white.swiftUIColor)

            // Display completed invited users
            ForEach(viewModel.invitedUsers) { user in
                itemsRow(
                    email: "User \(user.userId.prefix(8))",
                    traffic: .size(size: packageToGB(user.packageId))
                )
            }

            // Display deferred rewards with claim button
            ForEach(viewModel.deferredRewards) { reward in
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        OneText(text: Loc.Common.premium, style: .openSansBold16)
                            .foregroundStyle(Asset.TextColor.white.swiftUIColor)
                        OneText(text: packageToGB(reward.rewardPackageId), style: .openSansRegular14)
                            .foregroundStyle(Asset.TextColor.grayNew.swiftUIColor)
                    }
                    Spacer()
                    OneButton(text: "Claim", style: .blue) {
                        Task {
                            await viewModel.claimReward(reward.uuid)
                        }
                    }
                    .frame(width: 80)
                }
                .padding()
                .background(Asset.BackgroundColor.glassDark.swiftUIColor.opacity(0.7))
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }

            if viewModel.invitedUsers.isEmpty && viewModel.deferredRewards.isEmpty {
                OneText(text: "No friends invited yet", style: .bodyRegular)
                    .foregroundStyle(Asset.TextColor.grayNew.swiftUIColor)
                    .padding(.top, 8)
            }
        }
    }

    private func packageToGB(_ packageId: String) -> String {
        guard let product = DualityConfig.Product.allCases.first(where: { $0.internalPackageId == packageId }) else {
            return packageId
        }
        guard let gbLimit = product.gbLimit else {
            return Loc.Subscriptions.Package.unlimited
        }
        return "\(gbLimit) \(Loc.Common.gb)"
    }
    
    private func itemsRow(email: String, traffic: Traffic) -> some View {
        HStack {
            OneText(text: email, style: .bodyRegular)
                .foregroundStyle(Asset.TextColor.grayNew.swiftUIColor)
            Spacer()
            switch traffic {
            case .size(let size):
                OneText(text: size, style: .openSansBold16)
                    .foregroundStyle(Asset.TextColor.grayNew.swiftUIColor)
            case .premium(let duration):
                VStack(spacing: 0) {
                    OneText(text: Loc.Common.premium, style: .openSansBold16)
                        .foregroundStyle(Asset.TextColor.grayNew.swiftUIColor)
                    OneText(text: duration, style: .openSansRegular10)
                        .foregroundStyle(Asset.TextColor.textPrimary.swiftUIColor)
                }
            }
        }
        .padding(.horizontal)
        .frame(height: 56)
        .background { Asset.BackgroundColor.glassDark.swiftUIColor
                .opacity(0.7)
        }
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
}

#Preview {
    let networkManager = NetworkManager()
    let service = ReferralService(networkManager: networkManager, appsFlyerConfig: ServicesDI.shared.appsFlyerConfig)
    let viewModel = ReferralViewModel(service: service)
    return ReferralView(viewModel: viewModel)
}
