import Foundation
import SwiftUI

struct RemoteVPNServer: Codable, Identifiable, Equatable {
    private enum CodingKeys : String, CodingKey {
        case id
        case countryCode = "country_code"
        case location
        case isPremium = "is_premium"
    }
    
    let id: String
    let countryCode: String?
    let location: String?
    let isPremium: Bool
}

extension RemoteVPNServer {
    var country: Country {
        Country(isoCode: countryCode ?? "")
    }
}

extension RemoteVPNServer {
    var flag: Flag? { countryCode.flatMap { .init(isoCode: $0) } }
    var isRouting: Bool { countryCode == Loc.CustomRouting.allcountry }
}

extension RemoteVPNServer: DropDownItem {
    func view() -> any View {
        CountryView(country: country)
    }
    
    @ViewBuilder
    static func serverPlaceholder(image: Image? = nil, country: String? = nil) -> some View {
        SelectionPlaceHolder(image: image, text: country ?? Loc.CustomRouting.selectedServer)
    }
}
