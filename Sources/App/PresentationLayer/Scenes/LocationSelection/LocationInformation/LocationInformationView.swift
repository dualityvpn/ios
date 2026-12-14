import SwiftUI

struct LocationInformationView: View {
    let locationViewModel: LocationInformationViewModel?
    let countryViewModel: CountryInformationViewModel?
    
    init(viewModel: LocationInformationViewModel?, countryViewModel: CountryInformationViewModel? = nil) {
        self.locationViewModel = viewModel
        self.countryViewModel = countryViewModel
    }
    
    var body: some View {
        if let country = countryViewModel?.country {
            HStack {
                country
                    .flag?
                    .makeRectangularSmallImageFlag
                Spacer.fixedWidth(12)
                OneText(text: country.country, style: .bodyRegular)
                    .foregroundColor(Asset.TextColor.textPrimary.swiftUIColor)
                Spacer()
            }
        }
        if let locationViewModel = locationViewModel {
            HStack {
                locationViewModel.connection.server?
                    .flag?
                    .makeRectangularSmallImageFlag
                Spacer.fixedWidth(12)
                OneText(text: (locationViewModel.connection.server?.location ?? Country(isoCode: locationViewModel.connection.server?.countryCode ?? "").country), style: .bodyRegular)
                    .foregroundColor(Asset.TextColor.textPrimary.swiftUIColor)
                Spacer()
            }
        }
    }
}

