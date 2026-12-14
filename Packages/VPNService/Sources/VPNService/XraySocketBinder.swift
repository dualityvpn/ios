import Foundation
import Network
import Darwin
import ObjectiveC.runtime

/// Phase 2 of the WiFi↔cellular fast reconnect: pins every socket xray dials to the
/// currently-active network interface via `setsockopt(fd, IP_BOUND_IF, …)`.
///
/// Xray-core exposes a "dialer controller" that fires for every outbound connection it
/// opens, handing us the raw socket fd before it connects. We bind that fd to
/// `activeIfaceIdx` (the index of the active interface, tracked from `NWPathMonitor`),
/// so after a handover new connections egress over the live interface instead of the
/// dead one. This is the iOS analogue of Android's `VpnService.protect(fd)`.
///
/// ## Runtime binding (no compile-time dependency on the new symbol)
///
/// The `LibXrayRegisterDialerController` gomobile export and its `LibXrayDialerController`
/// protocol only exist once the `LibXray.xcframework` is rebuilt with the Phase 2 Go
/// patch (see docs/PHASE2_LIBXRAY_SOCKET_BINDING.md). To keep the app compiling and
/// running against the *current* xcframework (where the symbol is absent), we resolve the
/// registration function dynamically with `dlsym`:
///
///   - If the symbol is present (rebuilt framework) → registration succeeds and sockets
///     get bound. Phase 2 is live.
///   - If it's absent (current framework) → we log once and no-op. The app still works
///     with Phase 1 only; nothing crashes.
///
/// This lets us land the Swift half now and flip Phase 2 on simply by shipping the new
/// binary — no further Swift change required.
final class XraySocketBinder: NSObject {

    /// Index of the active interface to bind new sockets to. 0 = don't bind (let the
    /// system route). Updated from the path monitor; read on xray's dialer threads, so
    /// access is synchronised.
    private let lock = NSLock()
    private var _activeIfaceIdx: UInt32 = 0

    /// Whether we've already attempted (and logged the result of) registration.
    private var didAttemptRegister = false
    private var isRegistered = false

    /// `os.Logger`-style callback into the provider's "netswitch" log.
    private let log: (String) -> Void

    init(log: @escaping (String) -> Void) {
        self.log = log
    }

    /// The interface index new xray sockets are bound to.
    var activeInterfaceIndex: UInt32 {
        get { lock.lock(); defer { lock.unlock() }; return _activeIfaceIdx }
        set { lock.lock(); _activeIfaceIdx = newValue; lock.unlock() }
    }

    /// Compute the active interface index from an `NWPath`, preferring
    /// wired > wifi > cellular > other (so a healthy WiFi isn't abandoned for cellular).
    /// Call from the path handler on every meaningful update and before every (re)start.
    func updateActiveInterfaceIndex(for path: Network.NWPath) {
        let preferred: [Network.NWInterface.InterfaceType] = [.wiredEthernet, .wifi, .cellular, .other]
        let usable = path.availableInterfaces.filter { $0.type != .loopback && path.usesInterfaceType($0.type) }
        let chosen = preferred.compactMap { type in usable.first { $0.type == type } }.first ?? usable.first
        activeInterfaceIndex = chosen.map { UInt32($0.index) } ?? 0
    }

    /// Register the dialer controller with xray. Idempotent and safe to call before every
    /// `LibXrayRunXray`. If the underlying framework lacks the symbol, this no-ops after
    /// logging once. Registration is process-wide in xray-core, so a single successful
    /// registration persists across restarts.
    func registerIfAvailable() {
        lock.lock()
        let alreadyRegistered = isRegistered
        let alreadyTried = didAttemptRegister
        lock.unlock()

        if alreadyRegistered { return }

        // Resolve `LibXrayRegisterDialerController` at runtime. gomobile exports it as a
        // C-callable trampoline in the framework's mach-o; `dlsym` finds it if present.
        // Signature (gomobile): void LibXrayRegisterDialerController(id<LibXrayDialerController>)
        // — it returns void, so the fn type must too (an NSString return would make Swift
        // message the (void) result and crash with an unrecognized selector).
        typealias RegisterFn = @convention(c) (AnyObject) -> Void
        guard let sym = dlsym(UnsafeMutableRawPointer(bitPattern: -2) /* RTLD_DEFAULT */, "LibXrayRegisterDialerController") else {
            if !alreadyTried {
                lock.lock(); didAttemptRegister = true; lock.unlock()
                log("netpath: socket-bind UNAVAILABLE — LibXrayRegisterDialerController not in framework (Phase 2 inactive; rebuild xcframework)")
            }
            return
        }

        // gomobile's generated registration wrapper may verify the argument via
        // `-conformsToProtocol:` rather than only `-respondsToSelector:`. Since the
        // `LibXrayDialerController` protocol isn't visible at compile time, dynamically
        // add conformance at runtime if the protocol is present. `protectFd:` is already
        // implemented (below), so this just makes the object advertise the protocol.
        if let proto = objc_getProtocol("LibXrayDialerController") {
            class_addProtocol(type(of: self), proto)
        }

        let register = unsafeBitCast(sym, to: RegisterFn.self)
        register(self)

        lock.lock()
        didAttemptRegister = true
        isRegistered = true
        lock.unlock()

        log("netpath: socket-bind ACTIVE — dialer controller registered (IP_BOUND_IF)")
    }

    /// gomobile `DialerController` protocol method. xray calls this for every outbound
    /// socket. We bind it to the active interface (IPv4 + IPv6). Returning `true` mirrors
    /// the Android `protectFd` contract.
    ///
    /// The Obj-C selector must match the gomobile-generated protocol
    /// (`LibXrayDialerController` with `- (BOOL)protectFd:(long)fd`), which is why this is
    /// `@objc(protectFd:)` on an `NSObject` subclass — the framework invokes it via the
    /// Obj-C runtime, so no compile-time protocol conformance is required.
    @objc(protectFd:)
    func protectFd(_ fd: Int) -> Bool {
        let idx = activeInterfaceIndex
        guard idx != 0 else { return true } // nothing to bind to; let the system route
        var value = idx
        let size = socklen_t(MemoryLayout<UInt32>.size)
        // IP_BOUND_IF (IPv4) and IPV6_BOUND_IF (IPv6). Best-effort: a socket is one family,
        // so exactly one of these succeeds; the other returns EINVAL, which we ignore.
        _ = setsockopt(Int32(fd), IPPROTO_IP, IP_BOUND_IF, &value, size)
        _ = setsockopt(Int32(fd), IPPROTO_IPV6, IPV6_BOUND_IF, &value, size)
        return true
    }
}
