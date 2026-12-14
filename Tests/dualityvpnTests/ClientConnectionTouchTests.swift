@testable import Duality_VPN
import Foundation
import Quick
import Nimble

class ClientConnectionTouchSpec: QuickSpec {
    override class func spec() {
        describe("The touch response of the backend") {
            func touch(_ json: String) throws -> ClientConnectionTouch? {
                try JSONDecoder()
                    .decode(OneResponseModel<ClientConnectionTouch>.self, from: Data(json.utf8))
                    .data
            }

            func touch(countryCode: String, ipAddress: String = "198.51.100.7") throws -> ClientConnectionTouch? {
                try touch("""
                {"meta": null, "errors": null, "data": {"location_info": {
                    "country_code": "\(countryCode)", "isp": "Example ISP",
                    "is_mobile_isp": false, "ip_address": "\(ipAddress)"
                }}}
                """)
            }

            it("reads the country and the address of the request") {
                let response = try touch(countryCode: "DE")

                expect(response?.country).to(equal(Country(isoCode: "de")))
                expect(response?.ipAddress).to(equal("198.51.100.7"))
            }

            it("has no country when the backend answers UNKNOWN") {
                let response = try touch(countryCode: "UNKNOWN", ipAddress: "unknown")

                expect(response).notTo(beNil())
                expect(response?.country).to(beNil())
                expect(response?.ipAddress).to(beNil())
            }

            it("has no country when the code is empty or not a two-letter code") {
                expect(try touch(countryCode: "")?.country).to(beNil())
                expect(try touch(countryCode: "D1")?.country).to(beNil())
            }

            it("has no country when the backend sends no location") {
                let response = try touch(#"{"data": {"location_info": null}}"#)

                expect(response).notTo(beNil())
                expect(response?.country).to(beNil())
                expect(response?.ipAddress).to(beNil())
            }
        }
    }
}
