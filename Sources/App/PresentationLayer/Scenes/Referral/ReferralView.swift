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
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    OneText(text: Loc.Referral.title, style: .openSansSemiBold24)
                        .foregroundStyle(Asset.TextColor.white.swiftUIColor)
                    #if os(macOS)
                        .padding(.top)
                    #endif
                    recommend
                        .padding(.top, 16)
                    OneText(text: Loc.Referral.rules, style: .captureRegular)
                        .foregroundStyle(Asset.TextColor.grayNew.swiftUIColor)
                        .padding(.top, 8)
                        .padding(.horizontal, 4)
                    share
                        .padding(.top, 24)
                    youInvated
                        .padding(.top, 32)
                    #if os(macOS)
                    Spacer.fixedHeight(20)
                        .padding(.bottom)
                    #endif
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollIndicators(.hidden)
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
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                OneText(text: Loc.Referral.Free.title, style: .openSansSemiBold)
                    .foregroundStyle(Asset.TextColor.white.swiftUIColor)
                Spacer(minLength: 0)
                OneText(text: Loc.Referral.Free.month, style: .openSansSemiBold12)
                    .foregroundStyle(Asset.TextColor.white.swiftUIColor)
                    .frame(height: 27)
                    .padding(.horizontal, 12)
                    .background(Asset.BackgroundColor.blueNew.swiftUIColor)
                    .clipShape(RoundedRectangle(cornerRadius: 30))
            }
            Divider()
                .overlay { Asset.TextColor.grayNew.swiftUIColor }
                .padding(.vertical, 12)
            VStack(alignment: .leading, spacing: 12) {
                step(1, Loc.Referral.Steps.link)
                step(2, Loc.Referral.Steps.connect)
                step(3, Loc.Referral.Steps.subscribe)
            }
        }
        .padding()
        .background { glassBackground }
    }

    private func step(_ number: Int, _ text: String) -> some View {
        HStack(spacing: 12) {
            OneText(text: "\(number)", style: .openSansSemiBold12)
                .foregroundStyle(Asset.TextColor.white.swiftUIColor)
                .frame(width: 24, height: 24)
                .background(Circle().fill(Asset.BackgroundColor.blueNew.swiftUIColor))
            OneText(text: text, style: .openSansRegular14)
                .foregroundStyle(Asset.TextColor.white.swiftUIColor)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var glassBackground: some View {
        ZStack {
            Asset.BackgroundColor.glassDark.swiftUIColor
                .opacity(0.4)
            BlurView(radius: 6)
        }
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
    
    private var share: some View {
        VStack(alignment: .leading, spacing: 8) {
            OneText(text: Loc.Referral.Share.title, style: .openSansSemiBold)
                .foregroundStyle(Asset.TextColor.white.swiftUIColor)
            OneButton(text: Loc.Referral.Share.shareLink, image: Asset.Images.linkIcon.swiftUIImage, style: .black) {
                viewModel.shareLink()
            }
            OneButton(text: Loc.Referral.Share.shareQR, image: Asset.Images.qrIcon.swiftUIImage, style: .black) {
                viewModel.showQRCode()
            }
        }
    }
    
    private var youInvated: some View {
        VStack(alignment: .leading, spacing: 8) {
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
                    OneButton(text: Loc.Referral.claim, style: .blue) {
                        Task {
                            await viewModel.claimReward(reward.uuid)
                        }
                    }
                    .fixedSize()
                }
                .padding()
                .background(Asset.BackgroundColor.glassDark.swiftUIColor.opacity(0.7))
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }

            if viewModel.invitedUsers.isEmpty && viewModel.deferredRewards.isEmpty {
                OneText(text: Loc.Referral.Invited.empty, style: .openSansRegular14)
                    .foregroundStyle(Asset.TextColor.grayNew.swiftUIColor)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background { glassBackground }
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
