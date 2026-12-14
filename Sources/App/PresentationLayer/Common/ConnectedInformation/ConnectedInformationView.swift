import SwiftUI

struct ConnectedInformationView: View {
    let speed: String = "--.-"
    let ping: String = "--"
    var body: some View {
        VStack(alignment: .trailing, spacing: 0) {
            OneText(text: "\(speed) \(Loc.Dashboard.ConnectedInformation.mbs)", style: .openSansSemiBold)
            OneText(text: Loc.Dashboard.ConnectedInformation.speed, style: .captureRegular)
            OneText(text: "\(ping) \(Loc.Dashboard.ConnectedInformation.ms)", style: .openSansSemiBold)
            OneText(text: Loc.Dashboard.ConnectedInformation.ping, style: .captureRegular)
        }
        .foregroundStyle(Asset.TextColor.white.swiftUIColor)
    }
}

#Preview {
    ConnectedInformationView()
}
