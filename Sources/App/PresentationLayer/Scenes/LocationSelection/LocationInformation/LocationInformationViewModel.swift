import Foundation
import NetworkLayer

@MainActor
final class LocationInformationViewModel: Identifiable, ObservableObject, Equatable {
    let connection: Connection
    let isSelected: Bool
    let isLockedByPremium: Bool
    
    init(
        connection: Connection,
        isSelected: Bool,
        isLockedByPremium: Bool
    ) {
        self.connection = connection
        self.isSelected = isSelected
        self.isLockedByPremium = isLockedByPremium
    }
    
    nonisolated static func == (lhs: LocationInformationViewModel, rhs: LocationInformationViewModel) -> Bool {
        lhs.id == rhs.id
    }
}
