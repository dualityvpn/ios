import SwiftUI

struct NetworkPrivacyView: View {
    @ObservedObject var viewModel: NetworkPrivacyViewModel

    init(viewModel: NetworkPrivacyViewModel) {
        self.viewModel = viewModel
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer.fixedHeight(24)
            OneSwitchView(
                viewModel: viewModel.routingSettings,
                additionalContent: {
                    Group {
                        if let country = viewModel.selectedCountry {
                            CountryView(country: country)
                        } else if viewModel.isLoading {
                            ProgressView()
                        }
                    }.eraseToAnyView()
                }()
            )
            Spacer.fixedHeight(24)
            OneSwitchView<EmptyView?>(viewModel: viewModel.killSwitchSettings, additionalContent: nil)
            Spacer()
        }
        .padding(.horizontal)
        .onAppear {
            viewModel.bind()
        }
        .navigationTitle(Loc.Network.title)
#if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
#endif
    }
}

#Preview {
    PresentationDI.shared.networkPrivacyView()
}
