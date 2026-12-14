@testable import Duality_VPN
import Foundation
import NetworkExtension
import Quick
import Nimble

class KillSwitchSettingSpec: QuickSpec {
    override class func spec() {
        describe("Kill switch setting") {
            let groupDefaults = UserDefaults(suiteName: GlobalConstants.appGroup)
            var storedValue: Any?

            beforeEach {
                storedValue = groupDefaults?.object(forKey: GlobalConstants.killSwitch)
                groupDefaults?.removeObject(forKey: GlobalConstants.killSwitch)
            }

            afterEach {
                groupDefaults?.set(storedValue, forKey: GlobalConstants.killSwitch)
            }

            it("is off when nothing is stored") {
                expect(GlobalUserDefaults.killSwitchEnabled.wrappedValue).to(beFalse())
            }

            it("keeps the value in the app group") {
                GlobalUserDefaults.killSwitchEnabled.wrappedValue = true

                expect(groupDefaults?.object(forKey: GlobalConstants.killSwitch)).toNot(beNil())
                expect(GlobalUserDefaults.killSwitchEnabled.wrappedValue).to(beTrue())

                GlobalUserDefaults.killSwitchEnabled.wrappedValue = false

                expect(GlobalUserDefaults.killSwitchEnabled.wrappedValue).to(beFalse())
            }
        }

        describe("Kill switch on the tunnel configuration") {
            it("sends all traffic into the tunnel when on") {
                let configuration = NETunnelProviderProtocol()

                VPNManager.applyKillSwitch(true, to: configuration)

                expect(configuration.includeAllNetworks).to(beTrue())
                expect(configuration.excludeLocalNetworks).to(beTrue())
            }

            it("leaves the routing to the tunnel settings when off") {
                let configuration = NETunnelProviderProtocol()
                configuration.includeAllNetworks = true

                VPNManager.applyKillSwitch(false, to: configuration)

                expect(configuration.includeAllNetworks).to(beFalse())
                expect(configuration.excludeLocalNetworks).to(beTrue())
            }

            it("keeps the system defaults for push notifications and cellular services") {
                let configuration = NETunnelProviderProtocol()

                VPNManager.applyKillSwitch(true, to: configuration)

                if #available(iOS 16.4, macOS 13.3, *) {
                    expect(configuration.excludeAPNs).to(beTrue())
                    expect(configuration.excludeCellularServices).to(beTrue())
                }
            }
        }
    }
}
