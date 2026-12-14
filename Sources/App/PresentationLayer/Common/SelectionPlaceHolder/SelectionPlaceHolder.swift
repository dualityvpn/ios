import SwiftUI

struct SelectionPlaceHolder: View {
    let image: Image?
    let text: String
    
    var body: some View {
        HStack {
            if let image {
                image
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                    .foregroundColor(Asset.TextColor.grayNew.swiftUIColor)
            }
            OneText(
                text: text,
                style: .bodyRegular
            )
            .foregroundColor(Asset.TextColor.grayNew.swiftUIColor)
        }
    }
}

#Preview {
    SelectionPlaceHolder(image:  Image(asset: Asset.Images.attachmentIcon), text: "Test")
}
