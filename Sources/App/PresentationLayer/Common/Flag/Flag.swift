import SwiftUI

struct Flag {
    let isoCode: String
}

extension Flag {
    var image: Image? { ImageAsset(name: "Flags/\(isoCode.lowercased())").swiftUIImage }
}

extension Flag {
    var makeSmallImageFlag: some View {
        Group {
            image?
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 24, height: 24)
                .cornerRadius(4)
        }
    }
    var makeRectangularSmallImageFlag: some View {
        Group {
            image?
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 22, height: 16)
                .cornerRadius(4)
        }
    }
}
