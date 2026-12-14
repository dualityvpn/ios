//
//  RouterSetupViewModel.swift
//  dualityvpn
//

import Foundation

/// The "Set up a router" screen. The router is set up from a computer, so the screen opens the
/// guide on the site or hands its link to the share sheet; it holds no setup of its own.
@MainActor
final class RouterSetupViewModel: ObservableObject {
    /// The guide on the site; nil when the build has no website address, and then both buttons
    /// are off.
    let guideURL: URL?

    /// The guide is shown in the in-app browser.
    @Published var isGuideOpen = false
    /// The link the share sheet is open with.
    @Published var sharedLink: URL?

    var areButtonsDisabled: Bool {
        guideURL == nil
    }

    init(guide: Result<RouterSetupGuide, Error>) {
        guideURL = try? guide.get().url
    }

    func didTapOpenGuide() {
        isGuideOpen = guideURL != nil
    }

    func didTapSendLink() {
        sharedLink = guideURL
    }
}
