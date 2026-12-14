import SwiftUI

struct blueBackgroundRoundedModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .foregroundStyle(Asset.TextColor.white.swiftUIColor)
            .padding(EdgeInsets(top: 4, leading: 12, bottom: 4, trailing: 12))
            .background(Asset.BackgroundColor.blueNew.swiftUIColor)
            .clipShape(RoundedRectangle(cornerRadius: 30))
    }
}

extension View {
    func blueBackgroundRounded() -> some View {
        self.modifier(blueBackgroundRoundedModifier())
    }
}
