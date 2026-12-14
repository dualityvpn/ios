import Foundation

@MainActor
final class CountrySelectionViewModel: ObservableObject {
    var selectedCountry: Country?
    @Published var countryInformation: [CountryInformationViewModel] = []
    
    init(countries: [Country], selectedCountry: Country? = nil) {
        self.selectedCountry = selectedCountry
        
        countryInformation = countries.map {
            
            CountryInformationViewModel(
                country: $0,
                isSelected: $0.isoCode == selectedCountry?.isoCode,
                isLockedByPremium: false
            )
        }
    }
}

