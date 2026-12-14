import SwiftUI

struct CountryView: View {
    let textColor: Color
    let isRectangleFlag: Bool
    init(country: Country, customText: String? = nil, connectedStatus: String? = nil, textColor: Color = Asset.TextColor.textPrimary.swiftUIColor, isRectangleFlag: Bool = false) {
        self.country = country
        self.customText = customText
        self.connectedStatus = connectedStatus
        self.textColor = textColor
        self.isRectangleFlag = isRectangleFlag
    }
    
    let country: Country
    let customText: String?
    let connectedStatus: String?
    
    var body: some View {
        HStack(spacing: 12) {
            if isRectangleFlag {
                country
                    .flag?
                    .makeRectangularSmallImageFlag
            } else {
                country
                    .flag?
                    .makeSmallImageFlag
            }
            
            VStack(alignment: .leading, spacing: 0) {
                OneText(text: customText ?? country.country, style: .bodyRegular)
                    .foregroundStyle(textColor)
                if let connectedStatus {
                    OneText(text: connectedStatus, style: .captureRegular)
                        .foregroundStyle(Asset.TextColor.grayNew.swiftUIColor)
                }
            }
        }
        .frame(height: 36)
    }
}

extension Country: DropDownItem {
    func view() -> any View {
        CountryView(country: self, isRectangleFlag: true)
    }
}

#Preview {
    CountryView(
        country: .networkMock
    )
    .padding()
}


