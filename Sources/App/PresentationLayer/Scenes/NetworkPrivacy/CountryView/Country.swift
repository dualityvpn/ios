import Foundation
import SwiftUI

struct Country: Codable, Equatable, Hashable, Identifiable {
    init(isoCode: String) {
        self.isoCode = isoCode
    }
    
    var id: String { country }
    let isoCode: String
}

extension Country: NetworkMockable {
    static var networkMock: Country {
        .init(isoCode: "USA")
    }
}

extension Country {
    var country: String {
        ServicesDI.shared.countryService.countryCodes[isoCode.uppercased()] ?? "Unknown"
    }
    
    var flag: Flag? {
        Flag(isoCode: isoCode.lowercased())
    }
}

extension Country {
    @ViewBuilder
    static func countryPlaceholder(image: Image? = nil) -> some View {
        SelectionPlaceHolder(image: image, text: Loc.CustomRouting.selectedCountry)
    }
}
