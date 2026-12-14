import SwiftUI

struct CountrySelectionView: View {
    @ObservedObject var viewModel: CountrySelectionViewModel
    @Environment(\.dismiss) var dismiss
    
    let onSelect: (Country) -> Void
    
    var body: some View {
        ScrollView {
            Spacer.fixedHeight(8)
            VStack(spacing: 28) {
                section(
                    name: nil,
                    content: servers
                )
                Spacer()
            }
        }
        .padding(16)
        .background(Asset.BackgroundColor.backgroundPrimary.swiftUIColor)
        
    }
    
    @ViewBuilder
    private func servers() -> some View {
        ForEach(viewModel.countryInformation) { country in
            Button(action: {
                onSelect(country.country)
                dismiss.callAsFunction()
            }, label: {
                LocationRowView(
                    content: LocationInformationView(viewModel: nil, countryViewModel: country),
                    isLockedByPremium: country.isLockedByPremium,
                    isSelected: country.isSelected
                )
            })
            .macOSButtonModifier()
            .divided(condition: country != viewModel.countryInformation.last)
        }
    }
    
    @ViewBuilder
    private func section<Content: View>(
        name: String?,
        description: String? = nil,
        accessability: (() -> AnyView)? = nil,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 4) {
                HStack {
                    if let name {
                        OneText(text: name, style: .openSansSemiBold)
                    }
                    Spacer()
                    if let accessability {
                        accessability()
                    }
                }
            }
            if let description {
                OneText(text: description, style: .bodyRegular)
                    .multilineTextAlignment(.leading)
            }
            content()
        }
    }
}
