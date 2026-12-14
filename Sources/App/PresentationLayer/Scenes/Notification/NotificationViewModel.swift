import Foundation
import Combine

final class NotificationViewModel: ObservableObject {
    
    @Published var notificationStatus: Bool = false
    
    lazy var localNetworkSettings: OneSwitchViewModel = OneSwitchViewModel(
        text: Loc.Notification.Switch.title,
        description: Loc.Notification.Switch.description,
        isOn: notificationStatus
    )
    
    private var cancellables = [AnyCancellable]()
    private var deleteIndex = 0
    private var deleteType: RoutingType = .direction
    
    func bind() {
        localNetworkSettings.$isOn.sink { [weak self] isOn in
            guard let self else { return }
        }.store(in: &cancellables)
    }
}
