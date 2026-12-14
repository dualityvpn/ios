import SwiftUI

struct CheckView: View {
    let isSelected: Bool
    var body: some View {
        Circle()
            .frame(width: 22, height: 22)
            .foregroundStyle(isSelected ? Asset.TextColor.textPrimary.swiftUIColor : Asset.TextColor.lightTextGray.swiftUIColor)
            .overlay(alignment: .center) {
                if isSelected {
                    Image(asset: Asset.Images.checkIcon)
                }
            }
    }
}
