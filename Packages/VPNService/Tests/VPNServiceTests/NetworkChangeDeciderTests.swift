import XCTest
@testable import VPNService

/// Fast, deterministic XCTest cases for the pure `NetworkChangeDecider` guard logic.
///
/// Uses a fake, injected clock — no real timers, no `NetworkExtension`, no waiting.
/// Time is advanced explicitly so the debounce / rate-cap / cooldown windows are
/// exercised with exact edges (no flakiness). Mirrors the Android JUnit suite 1:1.
final class NetworkChangeDeciderTests: XCTestCase {

    /// Manually advanced clock backed by a mutable `Date`.
    private final class FakeClock {
        var now: Date
        init(_ start: Date = Date(timeIntervalSince1970: 1_000)) { self.now = start }
        func advance(_ seconds: TimeInterval) { now.addTimeInterval(seconds) }
        var closure: () -> Date { { [unowned self] in self.now } }
    }

    private let wifi = NetworkChangeDecider.PathSignature(
        status: "satisfied",
        transportRank: .wifi,
        interfaces: "wired=false wifi=true cell=false ifaces=[wifi:1]",
        expensive: false,
        constrained: false
    )

    private let cellular = NetworkChangeDecider.PathSignature(
        status: "satisfied",
        transportRank: .cellular,
        interfaces: "wired=false wifi=false cell=true ifaces=[cellular:2]",
        expensive: true,
        constrained: false
    )

    private func makeDecider(_ clock: FakeClock) -> NetworkChangeDecider {
        NetworkChangeDecider(clock: clock.closure)
    }

    /// Drive one signature through the swallowed-first-update cold start.
    private func prime(_ d: NetworkChangeDecider, with sig: NetworkChangeDecider.PathSignature) {
        XCTAssertNil(d.onPathUpdate(sig).fireAt, "first update must be swallowed")
    }

    // (a) WiFi -> cellular is a meaningful change -> fires after debounce.
    func testWifiToCellular_meaningfulChange_firesAfterDebounce() {
        let clock = FakeClock()
        let d = makeDecider(clock)
        prime(d, with: wifi)

        let decision = d.onPathUpdate(cellular)
        XCTAssertTrue(decision.meaningful, "wifi->cell must be meaningful")
        XCTAssertEqual(decision.fireAt, clock.now.addingTimeInterval(1.0))

        clock.advance(1.0)
        XCTAssertTrue(d.onDebounceElapsed(), "must fire after debounce window")
    }

    // (b) Duplicate WiFi churn (same signature) -> no fire.
    func testDuplicateWifiChurn_sameSignature_noFire() {
        let clock = FakeClock()
        let d = makeDecider(clock)
        prime(d, with: wifi)

        for _ in 0..<5 {
            let decision = d.onPathUpdate(wifi)
            XCTAssertFalse(decision.meaningful, "identical signature is not meaningful")
            XCTAssertNil(decision.fireAt)
        }
    }

    // (c) First callback is swallowed (startup is not a handover).
    func testFirstCallback_isSwallowed() {
        let clock = FakeClock()
        let d = makeDecider(clock)

        let first = d.onPathUpdate(wifi)
        XCTAssertFalse(first.meaningful, "first update must be swallowed")
        XCTAssertNil(first.fireAt)
        XCTAssertEqual(d.lastSignature, wifi)
    }

    // (d) Burst of 5 callbacks within 200ms -> exactly ONE fire after the debounce window.
    func testBurstWithinDebounce_collapsesToSingleFire() {
        let clock = FakeClock()
        let d = makeDecider(clock)
        prime(d, with: wifi)

        var lastFireAt: Date?
        let sigs = [cellular, wifi, cellular, wifi, cellular]
        for (i, sig) in sigs.enumerated() {
            clock.advance(0.04) // 5 * 40ms = 200ms total
            let decision = d.onPathUpdate(sig)
            XCTAssertTrue(decision.meaningful, "change #\(i) must be meaningful")
            lastFireAt = decision.fireAt
        }

        // Only the last (re-armed) debounce deadline survives; simulate it firing.
        clock.now = lastFireAt!
        XCTAssertTrue(d.onDebounceElapsed(), "exactly one restart after the burst")
    }

    // (e) Rate cap: 4 restarts within 20s -> 4th suppressed + cooldown engaged.
    func testRateCap_fourthWithinWindow_suppressedAndCooldownEngaged() {
        let clock = FakeClock()
        let d = makeDecider(clock)
        prime(d, with: wifi)

        for i in 0..<3 {
            _ = d.onPathUpdate(i % 2 == 0 ? cellular : wifi)
            clock.advance(1.0)
            XCTAssertTrue(d.onDebounceElapsed(), "restart \(i + 1) should fire")
        }

        _ = d.onPathUpdate(wifi)
        XCTAssertFalse(d.onDebounceElapsed(), "4th restart within 20s must be suppressed")

        clock.advance(5.0)
        _ = d.onPathUpdate(cellular)
        XCTAssertFalse(d.onDebounceElapsed(), "still suppressed during cooldown")
    }

    // (f) After cooldown expires, fires again.
    func testAfterCooldownExpires_firesAgain() {
        let clock = FakeClock()
        let d = makeDecider(clock)
        prime(d, with: wifi)

        for i in 0..<3 {
            _ = d.onPathUpdate(i % 2 == 0 ? cellular : wifi)
            clock.advance(1.0)
            XCTAssertTrue(d.onDebounceElapsed())
        }
        _ = d.onPathUpdate(wifi)
        XCTAssertFalse(d.onDebounceElapsed(), "cap hit -> suppressed + 30s cooldown")

        clock.advance(30.001)
        _ = d.onPathUpdate(cellular)
        XCTAssertTrue(d.onDebounceElapsed(), "after cooldown expires, restarts resume")
    }

    // (g) wired > wifi > cellular preference: with WiFi present, no-op churn produces no
    // fire; losing WiFi to cellular IS a meaningful switch.
    func testTransportPreference_wifiPresentDoesNotSwitchToCellular() {
        let clock = FakeClock()
        let d = makeDecider(clock)

        // WiFi is the chosen transport even though cellular is also present.
        let wifiActive = NetworkChangeDecider.PathSignature(
            status: "satisfied",
            transportRank: .wifi,
            interfaces: "wired=false wifi=true cell=true ifaces=[wifi:1,cellular:2]",
            expensive: false,
            constrained: false
        )
        prime(d, with: wifiActive)

        // Same preferred-WiFi path reported again -> identical signature -> no fire.
        let same = d.onPathUpdate(wifiActive)
        XCTAssertFalse(same.meaningful, "WiFi still preferred -> not a switch to cellular")
        XCTAssertNil(same.fireAt)
        XCTAssertEqual(d.lastSignature?.transportRank, .wifi)

        // WiFi drops, cellular becomes the chosen transport -> meaningful.
        let switched = d.onPathUpdate(cellular)
        XCTAssertTrue(switched.meaningful, "losing WiFi to cellular IS a meaningful switch")
        XCTAssertEqual(d.lastSignature?.transportRank, .cellular)
    }
}
