import SwiftUI

struct Toast: Equatable, Hashable, Identifiable {
    var id = UUID()
    init(message: String, description: String? = nil, accessory: ToastAccessory? = nil) {
        self.message = message
        self.description = description
        self.accessory = accessory
    }
    
    let message: String
    let description: String?
    let accessory: ToastAccessory?
    let duration: Double = 4.5
}

struct ToastAccessory: Equatable, Hashable {
    @ViewBuilder
    let view: () -> AnyView
    let onTap: () -> Void
    
    static func == (
        lhs: ToastAccessory,
        rhs: ToastAccessory
    ) -> Bool {
        return true
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine("")
    }
}


extension Toast {
    static func trafficToast(limits: NetworkLimits, onTap: @escaping () -> Void) -> Toast {
        Toast(
            message: "All traffic limit used up!",
            description: limits.limits.nextResetTextAlert,
            accessory: ToastAccessory(
                view: EmptyView().eraseToAnyView,
                onTap: onTap
            )
        )
    }

    static func policyAcceptanceToast() -> Toast {
        Toast(
            message: Loc.PolicyAcceptance.Error.title,
            description: Loc.PolicyAcceptance.Error.description,
            accessory: ToastAccessory(
                view: {
                    AnyView(
                        OneText(text: Loc.PolicyAcceptance.Button.accept, style: .captureRegular)
                            .foregroundStyle(Asset.TextColor.titleBlue.swiftUIColor)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Asset.BackgroundColor.whitePrimary.swiftUIColor)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    )
                },
                onTap: {
                    DeeplinkExecutor.executeDeeplink(DeeplinkExecutor.Deeplink.policyAcceptance)
                }
            )
        )
    }
}
