import SwiftUI

struct PremiumButton: View {
    var body: some View {
        HStack(spacing: 4) {
            Image(asset: Asset.Images.lightningIcon)
                .renderingMode(.template)
                .foregroundStyle(Asset.TextColor.blueNew.swiftUIColor)
            #if os(iOS)
            OneText(text: Loc.Common.premium, style: .openSansSemiBold12)
                .foregroundStyle(Asset.TextColor.white.swiftUIColor)
            #else
            OneText(text: Loc.Common.premium, style: .openSansSemiBold)
                .foregroundStyle(Asset.TextColor.white.swiftUIColor)
                .offset(y: 1)
            #endif
            
        }
        .padding(EdgeInsets(top: 6, leading: 12, bottom: 6, trailing: 12))
        .background {
            Asset.BackgroundColor.blackPrimary.swiftUIColor
                .opacity(0.4)
        }
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}

#Preview {
    PremiumButton()
}
