import SwiftUI

struct LocationRowView<Content>: View where Content: View {
    let content: Content
    let isLockedByPremium: Bool
    let isSelected: Bool
    
    var body: some View {
        VStack {
            HStack(spacing: 0) {
                content
                Spacer()
                if isLockedByPremium {
                    OneButton(text: Loc.Common.premium, style: .minimizedBlue, onTap: { })
                    Spacer.fixedWidth(8)
                }
                
                CheckView(isSelected: isSelected)
            }
        }
        .frame(height: 48)
    }
}

@available(iOS 17, macOS 14, *)
#Preview {
    LocationRowView(
        content: LocationInformationView(
            viewModel: .init(
                connection: .remoteServer(PreviewModels.remoteVPNServer),
                isSelected: true,
                isLockedByPremium: true
            )
        ), isLockedByPremium: false,
        isSelected: false
    )
}
