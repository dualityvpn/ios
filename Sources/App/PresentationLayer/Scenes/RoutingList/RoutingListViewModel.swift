import SwiftUI
import Combine

class RoutingListViewModel: ObservableObject {
    @Published var rules = [UserRoutingModel]()
    
    private let routingRepository: RoutingRepositoryProtocol
    private var routingSubscription: AnyCancellable?
    
    init(routingRepository: RoutingRepositoryProtocol) {
        self.routingRepository = routingRepository
        
        routingSubscription = routingRepository.currentRoutingsPublisher.sink { [weak self] userRoutingRulse in
            self?.rules = userRoutingRulse
        }
    }
    
    /// Deletes a rule from the list at given offsets
    func deleteRule(rule: UserRoutingModel) {
        routingRepository.deleteUserRouting(by: rule)
//        rules.remove(atOffsets: offsets)
    }
    
    func getIndexRules(rule: UserRoutingModel) -> Int? {
        rules.firstIndex { $0.id == rule.id }
    }
    
}
