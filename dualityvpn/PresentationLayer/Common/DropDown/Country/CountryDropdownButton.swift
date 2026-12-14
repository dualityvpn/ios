import SwiftUI

struct CountryDropdownButton<Placeholder, Item: DropDownItem>: View where Placeholder: View {
    var placeholder: Placeholder
    var isSelected = false
    var selectedItem: (Item)?
    var action: () -> ()
    var body: some View {
        VStack {
            Button(action: {
                action()
            }) {
                HStack {
                    if let selectedItem {
                        selectedItem.view()
                            .foregroundColor(Asset.TextColor.textPrimary.swiftUIColor)
                            .eraseToAnyView()
                    } else {
                        placeholder
                            .foregroundColor(Asset.TextColor.textPrimary.swiftUIColor)
                            .frame(height: 40)
                    }
                    Spacer()
                    Image(systemName: "chevron.down")
                        .foregroundStyle( (selectedItem != nil) ? Asset.BackgroundColor.blackPrimary.swiftUIColor :  Asset.BackgroundColor.gray4.swiftUIColor )
                        .frame(width: 24, height: 24)
                }
                .padding(.horizontal, 16)
                
            }
            .frame(height: 52)
            .overlay(content: {
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Asset.TextColor.textPrimary.swiftUIColor, lineWidth: 1)
                    .padding(.horizontal, 1)
            })
            .macOSButtonModifier()
        }
    }
    
}
