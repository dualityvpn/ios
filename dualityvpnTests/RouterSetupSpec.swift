@testable import Duality_VPN
import Foundation
import Quick
import Nimble

class RouterSetupSpec: QuickSpec {
    override class func spec() {
        describe("The router setup guide") {
            it("is the page /router of the site") {
                let guide = RouterSetupGuide(websiteURL: URL(string: "https://example.com")!)

                expect(guide.url.absoluteString).to(equal("https://example.com/router"))
            }

            it("takes the site from website_url of the environment file") {
                let data = try JSONSerialization.data(withJSONObject: ["website_url": "https://example.com"])
                let file = try JSONDecoder().decode(EnvironmentFile.self, from: data)

                expect(try RouterSetupGuide(file: file).url.absoluteString).to(equal("https://example.com/router"))
            }

            it("has no address when the environment file has no website_url") {
                let data = try JSONSerialization.data(withJSONObject: ["env": "dev"])
                let file = try JSONDecoder().decode(EnvironmentFile.self, from: data)

                expect { try RouterSetupGuide(file: file) }.to(throwError(EnvironmentFileError.missing(key: "website_url")))
            }
        }
    }
}

class SideMenuRowsSpec: QuickSpec {
    override class func spec() {
        describe("The side menu") {
            it("shows the router row after My account and Settings") {
                expect(SideMenuRowType.menuItems).to(equal([.account, .settings, .routerSetup]))
            }

            it("marks only the router row as new") {
                expect(SideMenuRowType.routerSetup.isNew).to(beTrue())
                expect(SideMenuRowType.account.isNew).to(beFalse())
                expect(SideMenuRowType.settings.isNew).to(beFalse())
            }
        }
    }
}

class RouterSetupViewModelSpec: AsyncSpec {
    override class func spec() {
        describe("RouterSetupViewModel") {
            let guide = RouterSetupGuide(websiteURL: URL(string: "https://example.com")!)

            it("opens the guide in the in-app browser") { @MainActor in
                let viewModel = RouterSetupViewModel(guide: .success(guide))

                viewModel.didTapOpenGuide()

                expect(viewModel.isGuideOpen).to(beTrue())
                expect(viewModel.guideURL?.absoluteString).to(equal("https://example.com/router"))
                expect(viewModel.sharedLink).to(beNil())
            }

            it("opens the share sheet with the guide's link") { @MainActor in
                let viewModel = RouterSetupViewModel(guide: .success(guide))

                viewModel.didTapSendLink()

                expect(viewModel.sharedLink?.absoluteString).to(equal("https://example.com/router"))
                expect(viewModel.isGuideOpen).to(beFalse())
            }

            it("turns both buttons off when the build has no website address") { @MainActor in
                let viewModel = RouterSetupViewModel(guide: .failure(EnvironmentFileError.missing(key: "website_url")))

                viewModel.didTapOpenGuide()
                viewModel.didTapSendLink()

                expect(viewModel.areButtonsDisabled).to(beTrue())
                expect(viewModel.isGuideOpen).to(beFalse())
                expect(viewModel.sharedLink).to(beNil())
            }
        }
    }
}
