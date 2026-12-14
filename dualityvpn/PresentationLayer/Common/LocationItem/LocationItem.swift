import SwiftUI

enum LocationItem: LocationSelectedItem, Identifiable {
    case excludeAll(isSelected: Bool)
    case server(RemoteVPNServer, isPremium: Bool, isSelected: Bool)
    case country(Country, isSelected: Bool)
    
    var id: String {
        switch self {
        case .excludeAll:
            return "excludeAll"
        case .server(let server, _, _):
            return server.id
        case .country(let country, _):
            return country.id
        }
    }
    
    func view() -> any View {
        switch self {
        case .excludeAll(let isSelected):
            return excludeAllView(isSelected: isSelected)
        case let .server( server, isPremium, isSelected):
            return LocationRowView(content: CountryView(country: server.country, isRectangleFlag: true), isLockedByPremium: isPremium, isSelected: isSelected)
                .divided()
        case let .country(country, isSelected):
            return LocationRowView(content: CountryView(country: country, isRectangleFlag: true), isLockedByPremium: false, isSelected: isSelected)
                .divided()
        }
    }
}


extension LocationItem {
    private func excludeAllView(isSelected: Bool) -> some View {
        HStack(alignment: .center, spacing: 12) {
            Asset.Images.excludeAll.swiftUIImage
            OneText(text: Loc.CustomRouting.MainServer.ExcludeAll.title, style: .bodyRegular)
                .foregroundColor(Asset.TextColor.textPrimary.swiftUIColor)
            Spacer()
            CheckView(isSelected: isSelected)
        }
        .padding(.vertical)
        .divided()
    }
    
    
}

protocol LocationSelectedItem: Identifiable {
    @ViewBuilder
    func view() -> any View
}
