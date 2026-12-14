final class RoutingSelectionInformationViewModel: Identifiable {
    let item: LocationItem
    let isSelected: Bool
    let isLockedByPremium: Bool
    
    init(item: LocationItem, isSelected: Bool, isLockedByPremium: Bool) {
        self.item = item
        self.isSelected = isSelected
        self.isLockedByPremium = isLockedByPremium
    }
}
