//
//  RouterSetupView.swift
//  dualityvpn
//

import SwiftUI

struct RouterSetupView: View {
    @StateObject var viewModel: RouterSetupViewModel

    var body: some View {
        VStack(alignment: .leading) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    OneText(text: Loc.Router.description, style: .bodyRegular)
                    VStack(alignment: .leading, spacing: 8) {
                        OneText(text: Loc.Router.supported, style: .openSansRegular14)
                        OneText(text: Loc.Router.computer, style: .openSansRegular14)
                    }
                    .foregroundColor(Asset.TextColor.grayNew.swiftUIColor)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 24)
            }
            Spacer.fixedHeight(16)
            OneButton(
                text: Loc.Router.openGuide,
                disabled: viewModel.areButtonsDisabled,
                style: .black
            ) {
                viewModel.didTapOpenGuide()
            }
            Spacer.fixedHeight(12)
            OneButton(
                text: Loc.Router.sendLink,
                disabled: viewModel.areButtonsDisabled,
                style: .white
            ) {
                viewModel.didTapSendLink()
            }
            .sheet(item: $viewModel.sharedLink) { url in
                ActivityViewController(activityItems: [url])
            }
#if os(macOS)
            .padding(.bottom)
#endif
        }
        .padding(.horizontal, 16)
        .navigationTitle(Loc.Router.title)
#if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
#endif
        .navigationDestination(isPresented: $viewModel.isGuideOpen) {
            if let url = viewModel.guideURL {
                WebView(url: url)
            }
        }
    }
}

struct RouterSetupView_Previews: PreviewProvider {
    static var previews: some View {
        PresentationDI.shared.routerSetupView()
    }
}
