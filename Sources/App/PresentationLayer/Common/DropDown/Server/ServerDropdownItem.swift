import SwiftUI

enum ServerDropdownItem: DropDownItem, Identifiable {
    case excludeAll
    case server(RemoteVPNServer)
    
    func view() -> any View {
        switch self {
        case .excludeAll:
            return excludeAllView()
        case .server(let server):
            return CountryView(country: server.country)
        }
    }
    
    var id: String {
        switch self {
        case .excludeAll:
            return "excludeAll"
        case .server(let server):
            return server.id
        }
    }
}

extension ServerDropdownItem {
    private func excludeAllView() -> some View {
        HStack(alignment: .center, spacing: 8) {
            Asset.Images.excludeAll.swiftUIImage
            VStack(alignment: .leading, spacing: 0) {
                OneText(text: Loc.CustomRouting.MainServer.ExcludeAll.title, style: .bodyRegular)
                    .foregroundColor(Asset.TextColor.textPrimary.swiftUIColor)
            }
        }
        .frame(height: 56)
    }
}
