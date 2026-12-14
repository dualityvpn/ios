//
//  ReferralViewModel.swift
//  DualityVPN
//
//  Created on 2025-10-17.
//

import Foundation
import SubscriptionService
import SwiftUI
#if os(iOS)
import UIKit
#else
import AppKit
#endif

@MainActor
final class ReferralViewModel: ObservableObject {

    // MARK: - Published Properties

    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var generatedLink: String?
    @Published var userID: String?
    @Published var showQRSheet: Bool = false
    @Published var qrCodeURL: String?
    @Published var invitedUsers: [InvitedUserInfo] = []
    @Published var deferredRewards: [DeferredReward] = []

    // MARK: - Marketing Constants

    /// Referral reward, in GB. Not backend-enforced here.
    let referralRewardGb = String(DualityConfig.Referral.rewardGb)

    // MARK: - Private Properties

    private let service: ReferralServiceProtocol

    // MARK: - Initialization

    init(service: ReferralServiceProtocol) {
        self.service = service
        self.userID = getUserID()
    }

    // MARK: - Public Methods

    /// Generates an AppsFlyer link using the user's profile ID and copies it to clipboard
    func shareLink() {
        guard let userID = getUserID() else {
            errorMessage = "Unable to get user ID. Please log in."
            return
        }

        isLoading = true

        service.generateAppsFlyerLink(userID: userID) { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false

                switch result {
                case .success(let link):
                    self?.generatedLink = link
                    self?.copyToClipboard(link)

                    // Show toast with user ID
                    let toast = Toast(
                        message: "Referral link copied!",
                        description: "Your ID: \(userID)"
                    )
                    PresentationDI.shared.toastHandler.showToast(toast)

                case .failure(let error):
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }

    /// Generates an AppsFlyer link and shows the QR code sheet
    func showQRCode() {
        guard let userID = getUserID() else {
            errorMessage = "Unable to get user ID. Please log in."
            return
        }

        isLoading = true

        service.generateAppsFlyerLink(userID: userID) { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false

                switch result {
                case .success(let link):
                    self?.qrCodeURL = link
                    self?.showQRSheet = true

                case .failure(let error):
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }

    /// Fetches invited users and deferred rewards
    func fetchInvitedUsers() async {
        do {
            let response = try await service.getInvitedUsers()
            self.invitedUsers = response.invitedUsers
            self.deferredRewards = response.deferredRewards
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }

    /// Claims a deferred reward
    func claimReward(_ rewardId: String) async {
        isLoading = true
        do {
            _ = try await service.claimDeferredReward(rewardId)
            await fetchInvitedUsers()  // Refresh data
        } catch {
            self.errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    // MARK: - Private Methods

    private func copyToClipboard(_ text: String) {
        #if os(iOS)
        UIPasteboard.general.string = text
        #else
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
        #endif
    }

    private func getUserID() -> String? {
        return ServicesDI.shared.profileRepository.profile?.userID
    }
}
