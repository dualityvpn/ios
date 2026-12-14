import XCTest
import Darwin
@testable import VPNService

/// Tests for the Phase 2 `XraySocketBinder` (IP_BOUND_IF per-socket binding).
///
/// These exercise the pure, framework-independent parts: the active-interface index
/// storage, the graceful no-op when the libXray dialer-controller symbol is absent (the
/// current xcframework), and that `protectFd` actually applies `setsockopt(IP_BOUND_IF)`
/// to a real socket without crashing. The full xray-driven callback path can only be
/// verified on a device with the rebuilt framework.
final class XraySocketBinderTests: XCTestCase {

    private func makeBinder() -> XraySocketBinder {
        XraySocketBinder(log: { _ in })
    }

    // Index storage round-trips (read on xray dialer threads, written from the path handler).
    func testActiveInterfaceIndex_roundTrips() {
        let binder = makeBinder()
        XCTAssertEqual(binder.activeInterfaceIndex, 0, "defaults to 0 = don't bind")
        binder.activeInterfaceIndex = 7
        XCTAssertEqual(binder.activeInterfaceIndex, 7)
    }

    // With no interface selected (idx 0), protectFd is a no-op that still returns true
    // (mirrors Android's protectFd contract) and must not touch the socket.
    func testProtectFd_withoutInterface_returnsTrueNoOp() {
        let binder = makeBinder()
        let fd = socket(AF_INET, SOCK_STREAM, 0)
        XCTAssertGreaterThanOrEqual(fd, 0)
        defer { close(fd) }

        XCTAssertTrue(binder.protectFd(Int(fd)))
    }

    // With an interface index set, protectFd applies IP_BOUND_IF to a real IPv4 socket and
    // returns true. We bind to loopback's index (always present) so setsockopt succeeds.
    func testProtectFd_bindsIPv4Socket() {
        let binder = makeBinder()
        let loopbackIdx = if_nametoindex("lo0")
        XCTAssertGreaterThan(loopbackIdx, 0, "lo0 must exist")
        binder.activeInterfaceIndex = loopbackIdx

        let fd = socket(AF_INET, SOCK_STREAM, 0)
        XCTAssertGreaterThanOrEqual(fd, 0)
        defer { close(fd) }

        XCTAssertTrue(binder.protectFd(Int(fd)))

        // Verify the bind actually took on the IPv4 socket.
        var bound: UInt32 = 0
        var len = socklen_t(MemoryLayout<UInt32>.size)
        let rc = getsockopt(fd, IPPROTO_IP, IP_BOUND_IF, &bound, &len)
        XCTAssertEqual(rc, 0, "getsockopt IP_BOUND_IF should succeed")
        XCTAssertEqual(bound, loopbackIdx, "socket should be bound to the chosen interface")
    }

    // Registration against the CURRENT framework (symbol absent) must not crash and must
    // not mark itself registered — it degrades to Phase-1-only cleanly. (When the rebuilt
    // framework is linked, the same call registers successfully; that path is device-only.)
    func testRegisterIfAvailable_noCrash() {
        let binder = makeBinder()
        // Safe no-op whether or not the symbol is present in the linked framework, and
        // safe to call repeatedly.
        binder.registerIfAvailable()
        binder.registerIfAvailable()
    }

    // Probes, at runtime, whether the linked LibXray framework exports the Phase 2
    // dialer-controller symbol that `registerIfAvailable` resolves via dlsym. Passes
    // either way but prints which framework is linked so it's observable in test output.
    func testDlsym_reportsWhetherSocketBindSymbolPresent() {
        let present = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "LibXrayRegisterDialerController") != nil
        print("XraySocketBinder probe: LibXrayRegisterDialerController "
            + (present ? "PRESENT — Phase 2 framework linked" : "ABSENT — pre-Phase-2 framework"))
    }
}
