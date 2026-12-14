import SwiftUI

struct OneSwitchView<AdditionalContent>: View where AdditionalContent: View {
    @ObservedObject var viewModel: OneSwitchViewModel
    let additionalContent: AdditionalContent?
    
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 0) {
                OneText(text: viewModel.text, style: .bodyRegular)
                Spacer()
                Toggle("", isOn: $viewModel.isOn)
                    .disabled(!viewModel.isEnabled)
                    .tint(viewModel.isEnabled ? Asset.BackgroundColor.blackPrimary.swiftUIColor : Asset.BackgroundColor.gray2.swiftUIColor)
                    .padding(.leading)
            }
            Spacer.fixedHeight(8)
            if let additionalContent {
                additionalContent
                Spacer.fixedHeight(16)
            }
            OneText(text: viewModel.description, style: .openSansRegular14)
                .foregroundStyle(Asset.TextColor.grayNew.swiftUIColor)
        }
        
    }
}

#Preview {
    OneSwitchView<EmptyView?>(viewModel:
        .init(
            text: "Block internet when VPN connection is interrupted",
            description: "Stay connected to local devices like printers or file servers while connected to the VPN. (Allow this only if you trust the people and devices on your network.)",
            isOn: true
        ), additionalContent: nil
    )
}
