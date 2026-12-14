import SwiftUI
import CoreLayer

struct AppInformationView: View {
    var body: some View {
        VStack(spacing: 4) {
            OneText(text: "\(Loc.Debug.appVersion): \(Bundle.main.releaseVersionNumber!)", style: .bodyRegular)
                .foregroundColor(Asset.TextColor.textGray.swiftUIColor)
            OneText(text: "\(Loc.Debug.buildNumber): \(Bundle.main.buildVersionNumber!)", style: .bodyRegular)
                .foregroundColor(Asset.TextColor.textGray.swiftUIColor)
        }
    }
}

#Preview {
    AppInformationView()
}
