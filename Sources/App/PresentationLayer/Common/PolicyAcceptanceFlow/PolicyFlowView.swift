import SwiftUI

struct PolicyFlowView: View {
    @ObservedObject var viewModel: PolicyFlowViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
#if os(iOS)
        NavigationView {
            content
                .navigationBarHidden(true)
        }
#else
        content
#endif
    }

    private var content: some View {
        VStack(spacing: 0) {
            if viewModel.isCompleted {
                completedView
            } else {
                currentPolicyView
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var currentPolicyView: some View {
        VStack(spacing: 0) {
            header
            webView
            bottomSection
        }
        .background(Asset.BackgroundColor.backgroundPrimary.swiftUIColor)
    }

    private var header: some View {
        HStack {
            Button(Loc.Common.cancel) {
                viewModel.cancelFlow()
            }
            .foregroundStyle(Asset.TextColor.textPrimary.swiftUIColor)
            .macOSButtonModifier()

            Spacer()

            OneText(
                text: "\(viewModel.currentStep + 1)/\(viewModel.totalSteps)",
                style: .bodyRegular
            )
            .foregroundStyle(Asset.TextColor.grayNew.swiftUIColor)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private var webView: some View {
        WebView(url: viewModel.currentURL)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .padding(.horizontal, 16)
    }

    private var bottomSection: some View {
        VStack(spacing: 16) {
            OneText(
                text: viewModel.currentTitle,
                style: .header
            )
            .foregroundStyle(Asset.TextColor.textPrimary.swiftUIColor)
            .multilineTextAlignment(.center)

            OneButton(
                text: Loc.PolicyAcceptance.Button.accept,
                style: .black
            ) {
                viewModel.acceptCurrentPolicy()
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 32)
        .padding(.top, 24)
    }

    private var completedView: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(asset: Asset.Images.checkIcon)
                .foregroundStyle(Asset.TextColor.titleBlue.swiftUIColor)
                .font(.system(size: 48))

            VStack(spacing: 12) {
                OneText(
                    text: Loc.PolicyAcceptance.Success.title,
                    style: .bodyRegular
                )
                .foregroundStyle(Asset.TextColor.textPrimary.swiftUIColor)

                OneText(
                    text: Loc.PolicyAcceptance.Success.subtitle,
                    style: .bodyRegular
                )
                .foregroundStyle(Asset.TextColor.grayNew.swiftUIColor)
                .multilineTextAlignment(.center)
            }

            Spacer()

            OneButton(
                text: Loc.Common.continue,
                style: .black
            ) {
                viewModel.completeFlow()
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
        .background(Asset.BackgroundColor.backgroundPrimary.swiftUIColor)
    }
}

@MainActor
final class PolicyFlowViewModel: ObservableObject {
    @Published var currentStep: Int = 0
    @Published var isCompleted: Bool = false

    private let onCompletion: () -> Void
    private let profileService: ProfileServiceProtocol

    let totalSteps = 3

    private let policies: [(title: String, url: URL)] = [
        (Loc.Settings.termsOfService, ServicesDI.shared.legalLinks.termsAndConditionsURL),
        (Loc.SignUp.Registration.privacyPolicy, ServicesDI.shared.legalLinks.privacyPolicyURL),
        (Loc.SignUp.Registration.bandwidthPolicy, ServicesDI.shared.legalLinks.bandwidthPolicyURL)
    ]

    var currentTitle: String {
        policies[currentStep].title
    }

    var currentURL: URL {
        policies[currentStep].url
    }

    init(profileService: ProfileServiceProtocol, onCompletion: @escaping () -> Void) {
        self.profileService = profileService
        self.onCompletion = onCompletion
    }

    func acceptCurrentPolicy() {
        if currentStep < totalSteps - 1 {
            currentStep += 1
        } else {
            // All policies have been viewed, now call the API
            Task {
                do {
                    try await profileService.acceptPolicy()
                    isCompleted = true
                } catch {
                    // Handle error - could show an error toast
                    PresentationDI.shared.toastHandler.showAlert(error: error)
                }
            }
        }
    }

    func completeFlow() {
        onCompletion()
    }

    func cancelFlow() {
        onCompletion()
    }
}
