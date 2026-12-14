import SwiftUI

struct OneSeparatorView: View {
    var color: Color = Asset.BackgroundColor.gray2.swiftUIColor
    var body: some View {
        Rectangle()
            .fill(color)
            .frame(height: 1)
    }
}

#Preview {
    OneSeparatorView()
}
