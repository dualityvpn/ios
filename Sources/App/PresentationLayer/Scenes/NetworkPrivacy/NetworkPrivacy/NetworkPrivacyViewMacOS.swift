import SwiftUI

struct NetworkPrivacyView: View {
    @ObservedObject var viewModel: NetworkPrivacyViewModel

    init(viewModel: NetworkPrivacyViewModel) {
        self.viewModel = viewModel
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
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
            OneSwitchView<EmptyView?>(viewModel: viewModel.killSwitchSettings, additionalContent: nil)
            Spacer()
        }
        .padding()
        .onAppear {
            viewModel.bind()
        }
        .navigationTitle(Loc.Network.title)
    }
}
