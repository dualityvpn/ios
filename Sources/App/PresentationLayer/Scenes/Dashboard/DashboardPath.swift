import SwiftUI

@MainActor
enum DashboardPath: Hashable {
    case privacyPolicy
    case premium
    case routing
    case onboardRouting
    
    @ViewBuilder
    func view() -> some View {
        switch self {
        case .privacyPolicy:
            PresentationDI.shared.networkPrivacyView()
        case .premium:
            PresentationDI.shared.subscriptionsView()
        case .routing:
            PresentationDI.shared.routingListView()
        case .onboardRouting:
            PresentationDI.shared.routingOnboardView()
        }
    }
}
