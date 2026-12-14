#if os(iOS)
import UIKit
#endif

final class NavigationBarConfigurator: AppConfiguratorProtocol {
    func configure() {
#if os(iOS)
        UINavigationBar.appearance().titleTextAttributes = [
            .font : UIFont.systemFont(ofSize: 17, weight: .semibold),
            .foregroundColor: Asset.TextColor.textPrimary.color(compatibleWith: .current)
        ]
        
        UIBarButtonItem.appearance().setBackButtonTitlePositionAdjustment(UIOffset(horizontal: 0, vertical: -1), for: .default)
        UINavigationBar.appearance().backIndicatorImage = Asset.Images.backNavigation.image
        UINavigationBar.appearance().backIndicatorTransitionMaskImage = Asset.Images.backNavigation.image
#endif
    }
}
