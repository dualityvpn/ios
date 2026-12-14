import Foundation

@MainActor
final class CountryInformationViewModel: Identifiable, ObservableObject, Equatable {
    let country: Country
    let isSelected: Bool
    let isLockedByPremium: Bool
    
    init(
        country: Country,
        isSelected: Bool,
        isLockedByPremium: Bool
    ) {
        self.country = country
        self.isSelected = isSelected
        self.isLockedByPremium = isLockedByPremium
    }
    
    nonisolated static func == (lhs: CountryInformationViewModel, rhs: CountryInformationViewModel) -> Bool {
        lhs.id == rhs.id
    }
}
