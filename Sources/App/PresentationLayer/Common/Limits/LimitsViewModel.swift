import Foundation
import SwiftUI

final class LimitsViewModel: ObservableObject {
    
    let limits: NetworkLimits
    var progress: Double {
        return Double(limits.limits.currentUsage)/Double(limits.limits.maxUsage ?? 0)
    }
    
    var colorProgressBar: Color {
        if progress <= 0.8 {
            return Asset.BackgroundColor.whitePrimary.swiftUIColor
        } else {
            return Asset.TextColor.red.swiftUIColor
        }
    }
    
    var currentMBColor: Color {
        if progress <= 0.8 {
            return Asset.TextColor.blueNew.swiftUIColor
        } else {
            return Asset.TextColor.red.swiftUIColor
        }
    }
    
    init(limits: NetworkLimits) {
        self.limits = limits
    }
    
}
