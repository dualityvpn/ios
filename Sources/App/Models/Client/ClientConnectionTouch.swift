import Foundation

/// The `data` of `GET /v1/client/connection/touch`: where the backend sees the request coming
/// from. Only the fields the app reads are decoded.
struct ClientConnectionTouch: Codable {
    let locationInfo: LocationInfo?

    struct LocationInfo: Codable {
        let countryCode: String
        let ipAddress: String

        enum CodingKeys: String, CodingKey {
            case countryCode = "country_code"
            case ipAddress = "ip_address"
        }
    }

    enum CodingKeys: String, CodingKey {
        case locationInfo = "location_info"
    }
}

extension ClientConnectionTouch {
    /// The country of the request, or `nil` when the backend could not resolve it: no location,
    /// `UNKNOWN`, or anything else that is not a two-letter ISO code.
    var country: Country? {
        guard let code = locationInfo?.countryCode,
              code.count == 2,
              code.allSatisfy({ $0.isASCII && $0.isLetter }) else {
            return nil
        }
        return Country(isoCode: code.lowercased())
    }

    /// The public IPv4 address of the request, or `nil` when the backend has none.
    var ipAddress: String? {
        guard let ipAddress = locationInfo?.ipAddress, ipAddress.isValidIPv4 else { return nil }
        return ipAddress
    }
}

extension ClientConnectionTouch: NetworkMockable {
    static var networkMock: ClientConnectionTouch {
        .init(locationInfo: .init(countryCode: "US", ipAddress: "192.0.2.1"))
    }
}
