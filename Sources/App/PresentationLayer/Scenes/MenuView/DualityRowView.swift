import SwiftUI

struct DualityRowView: View {
    init(
        imageAsset: ImageAsset,
        title: String,
        foregroundColor: Color,
        isDisclosureHidden: Bool = false,
        dividerLeadingPadding: CGFloat = 28,
        isNew: Bool = false
    ) {
        self.imageAsset = imageAsset
        self.title = title
        self.foregroundColor = foregroundColor
        self.isDisclosureHidden = isDisclosureHidden
        self.dividerLeadingPadding = dividerLeadingPadding
        self.isNew = isNew
    }
    
    let imageAsset: ImageAsset
    let title: String
    let foregroundColor: Color
    let isDisclosureHidden: Bool
    let dividerLeadingPadding: CGFloat
    let isNew: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Image(asset: imageAsset)
                    .renderingMode(.template)
                    .foregroundColor(foregroundColor)
                Spacer.fixedWidth(12)
                OneText(text: title, style: .bodyRegular)
                    .foregroundColor(foregroundColor)
                Spacer()
                if isNew {
                    OneText(text: Loc.Settings.new, style: .openSansSemiBold12)
                        .blueBackgroundRounded()
                }
                if !isDisclosureHidden {
                    Image(asset: Asset.Images.disclosure)
                        .renderingMode(.template)
                        .foregroundColor(foregroundColor)
                }
            }
            .frame(height: 24)
            OneSeparatorView()
                .padding(EdgeInsets(top: 12, leading: dividerLeadingPadding , bottom: 12, trailing: 0))
        }
    }
}

#Preview {
    DualityRowView(
        imageAsset: Asset.Images.email,
        title: "Email",
        foregroundColor: .black
    )
}

