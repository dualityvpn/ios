import SwiftUI

struct DividedModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .overlay(alignment: .bottomLeading) {
                Divider()
                    .frame(maxWidth: .infinity, maxHeight: 1)
                    .background(Asset.BackgroundColor.gray2.swiftUIColor)
                    .padding(.leading, 32)
            }
    }
}
