import SwiftUI

struct BlurView: View {
    
    let radius: CGFloat
    
    @ViewBuilder
    var body: some View {
        Asset.BackgroundColor.glassDark.swiftUIColor
            .opacity(0.8)
    }
    
}
