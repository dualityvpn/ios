//
//  EnterCodeViewModel.swift
//  DualityVPN
//

import Combine
import Foundation

/// The one "Enter a code" field: a voucher key, a referral code or a promo code, sent as typed
@MainActor
final class EnterCodeViewModel: ObservableObject {
    @Published var isRedeemDisabled = true
    @Published var isLoading = false
    @Published var isShowingResult = false
    @Published private(set) var resultMessage = ""

    lazy var codeViewModel = OneFieldViewModel(placeholder: Loc.Code.placeholder, onChangeText: { [weak self] _ in
        self?.updateRedeemDisabled()
    })

    private let codeRepository: CodeRepositoryProtocol
    private let dateFormatter: DateFormatter

    init(codeRepository: CodeRepositoryProtocol, locale: Locale = .current) {
        self.codeRepository = codeRepository
        let dateFormatter = DateFormatter()
        dateFormatter.locale = locale
        dateFormatter.dateStyle = .long
        dateFormatter.timeStyle = .none
        self.dateFormatter = dateFormatter
    }

    func didTapRedeem() {
        Task {
            await redeem()
        }
    }

    func redeem() async {
        let code = typedCode
        guard !code.isEmpty, !isLoading else { return }

        isLoading = true
        updateRedeemDisabled()
        do {
            let redeemed = try await codeRepository.redeem(code)
            resultMessage = message(for: redeemed)
            isShowingResult = true
        } catch {
            codeViewModel.error = Self.message(for: error)
        }
        isLoading = false
        updateRedeemDisabled()
    }

    func message(for redeemed: RedeemedCode) -> String {
        switch redeemed {
        case .voucher(let voucher):
            return Loc.Code.Voucher.redeemed(
                Self.planName(accessLevel: voucher.accessLevel),
                dateFormatter.string(from: voucher.accessUntil)
            )
        case .referral:
            return Loc.Code.Referral.applied
        }
    }

    static func message(for error: Error) -> String {
        switch error {
        case let refusal as CodeRedeemError:
            return refusal.message
        case let networkError as NetworkError:
            return networkError.localizedDescription
        default:
            return Loc.NetworkError.unknown
        }
    }

    /// Spaces around what was pasted are not part of the code; the rest is sent as typed
    private var typedCode: String {
        codeViewModel.text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func updateRedeemDisabled() {
        isRedeemDisabled = isLoading || typedCode.isEmpty
    }

    private static func planName(accessLevel: String) -> String {
        switch UserProfile.Subscription.AccessLevel(rawValue: accessLevel) {
        case .premium:
            return Loc.Common.premium
        case .basic:
            return Loc.Account.Subscription.SubscriptionType.basic
        case .none:
            return accessLevel.capitalized
        }
    }
}

extension CodeRedeemError {
    var message: String {
        switch self {
        case .notFound:
            return Loc.Code.Error.notFound
        case .alreadyRedeemed:
            return Loc.Code.Error.alreadyRedeemed
        case .unavailable:
            return Loc.Code.Error.unavailable
        case .activeSubscription:
            return Loc.Code.Error.activeSubscription
        case .tooManyAttempts:
            return Loc.Code.Error.tooManyAttempts
        case .ownCode:
            return Loc.Code.Error.ownCode
        case .expired:
            return Loc.Code.Error.expired
        case .alreadyUsed:
            return Loc.Code.Error.alreadyUsed
        case .unlimitedTraffic:
            return Loc.Code.Error.unlimitedTraffic
        }
    }
}
