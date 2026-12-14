import Foundation

final class RoutingSelectionViewModel: ObservableObject {
    var selectedItem: LocationItem?
    @Published var itemsInformation: [RoutingSelectionInformationViewModel] = []
    
    init(items: [LocationItem], selectedItem: LocationItem? = nil) {
        self.selectedItem = selectedItem
        
        itemsInformation = items.map {
            
            RoutingSelectionInformationViewModel(
                item: $0,
                isSelected: $0.id == selectedItem?.id,
                isLockedByPremium: false
            )
        }
    }
}


