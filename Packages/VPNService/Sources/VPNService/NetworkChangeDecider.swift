import Foundation

/// Pure, framework-free decision logic for the WiFi <-> cellular fast-reconnect guard.
///
/// This type owns everything about *whether* and *when* to restart the tunnel stack on
/// an underlying-network change, with NO dependency on `NetworkExtension` /
/// `Network.NWPath` / dispatch timers. `DualityVPNProvider` maps `NWPath` into a plain
/// ``NetworkChangeDecider/PathSignature`` and drives this decider; when the decider says
/// "fire" the provider performs the actual stop→start restart.
///
/// Responsibilities (all pure, all deterministic under an injected clock):
///  - **signature diff**: only a meaningful path change is interesting,
///  - **first-update swallow**: the first signature after connect is "current network",
///    not a handover,
///  - **debounce**: a burst of `NWPath` callbacks collapses into a single restart,
///  - **rate-cap ring buffer + cooldown**: anti-loop safety valve.
///
/// - Note: This type is NOT thread-safe. The provider must call it from its single serial
///   `networkChangeQueue`, exactly as the inline logic did before.
///
/// ### Usage contract (mirrors the old inline behavior 1:1)
/// The provider calls ``onPathUpdate(_:)`` for every mapped callback. If it returns a
/// ``Decision`` whose ``Decision/fireAt`` is non-nil, the provider (re)arms a single
/// debounced work item for that deadline; a subsequent ``onPathUpdate(_:)`` cancels and
/// replaces it. When the work item runs the provider calls ``onDebounceElapsed()``, and
/// iff that returns `true` it performs the restart.
public final class NetworkChangeDecider {

    /// Tunables — identical values to the previous inline `NetSwitch` constants.
    public struct Config: Sendable {
        /// Collapse the burst of `NWPath` callbacks a handover emits into a single restart.
        public var debounceSeconds: TimeInterval
        /// Anti-loop safety valve: more than this many restarts inside the window backs off.
        public var rateCapMaxRestarts: Int
        public var rateCapWindowSeconds: TimeInterval
        public var rateCapCooldownSeconds: TimeInterval

        public init(
            debounceSeconds: TimeInterval = 1.0,
            rateCapMaxRestarts: Int = 3,
            rateCapWindowSeconds: TimeInterval = 20.0,
            rateCapCooldownSeconds: TimeInterval = 30.0
        ) {
            self.debounceSeconds = debounceSeconds
            self.rateCapMaxRestarts = rateCapMaxRestarts
            self.rateCapWindowSeconds = rateCapWindowSeconds
            self.rateCapCooldownSeconds = rateCapCooldownSeconds
        }
    }

    /// Transport preference rank (wired > wifi > cellular; lower = preferred).
    public enum TransportRank: Int, Sendable {
        case wired = 0
        case wifi = 1
        case cellular = 2
        case other = 3
        case none = 9
    }

    /// A plain, comparable description of the active network path. Two signatures are
    /// "the same path" iff they are `==`. Transport rank is wired > wifi > cellular so a
    /// healthy WiFi isn't abandoned for cellular unnecessarily.
    public struct PathSignature: Equatable, Sendable {
        /// e.g. "satisfied" / "unsatisfied" — whether there is an active path.
        public var status: String
        /// Rank of the best transport in use.
        public var transportRank: TransportRank
        /// Stable description of the interfaces/transports in use (order-normalized upstream).
        public var interfaces: String
        public var expensive: Bool
        public var constrained: Bool

        public init(
            status: String,
            transportRank: TransportRank,
            interfaces: String,
            expensive: Bool,
            constrained: Bool
        ) {
            self.status = status
            self.transportRank = transportRank
            self.interfaces = interfaces
            self.expensive = expensive
            self.constrained = constrained
        }

        /// No active path.
        public static let unsatisfied = PathSignature(
            status: "unsatisfied",
            transportRank: .none,
            interfaces: "",
            expensive: false,
            constrained: false
        )
    }

    /// Outcome of ``onPathUpdate(_:)``.
    public struct Decision: Equatable, Sendable {
        /// True iff this update was a meaningful change worth (re)arming the debounce for.
        public let meaningful: Bool
        /// Absolute time at which the provider should invoke ``onDebounceElapsed()``, or nil.
        public let fireAt: Date?

        public static let ignore = Decision(meaningful: false, fireAt: nil)
    }

    private let clock: () -> Date
    private let config: Config

    // All state below is single-threaded (provider's serial networkChangeQueue).
    private var didReceiveInitial = false
    private var currentSignature: PathSignature?
    private var restartTimestamps: [Date] = []
    private var rateCapCooldownUntil: Date?

    /// For observability/tests: the last signature the decider settled on.
    public var lastSignature: PathSignature? { currentSignature }

    public init(config: Config = Config(), clock: @escaping () -> Date) {
        self.config = config
        self.clock = clock
    }

    /// Reset all decision state. Called by the provider's `startPathMonitor()` so a fresh
    /// monitoring session behaves like a cold start (first update swallowed, empty
    /// rate-cap buffer).
    public func reset() {
        didReceiveInitial = false
        currentSignature = nil
        restartTimestamps.removeAll()
        rateCapCooldownUntil = nil
    }

    /// Feed one mapped path signature. Handles first-update swallow and signature diff,
    /// and reports whether the provider should (re)arm the debounce timer.
    ///
    /// The first call after ``reset()`` records the signature and is swallowed. Later
    /// calls with an unchanged signature are ignored. A changed signature asks the
    /// provider to (re)arm a debounce firing at `now + debounceSeconds`.
    public func onPathUpdate(_ signature: PathSignature) -> Decision {
        let hasMeaningfulChange = currentSignature != signature
        currentSignature = signature

        guard didReceiveInitial else {
            didReceiveInitial = true
            return .ignore
        }

        guard hasMeaningfulChange else { return .ignore }

        return Decision(meaningful: true, fireAt: clock().addingTimeInterval(config.debounceSeconds))
    }

    /// Invoked by the provider when the debounce work item runs. Applies the rate-cap /
    /// cooldown safety valve and returns `true` iff the provider should perform a restart.
    ///
    /// A `true` result records the restart in the ring buffer. When the buffer is full
    /// within the window, a cooldown is engaged and `false` is returned until it expires.
    public func onDebounceElapsed() -> Bool {
        let now = clock()

        if let cooldownUntil = rateCapCooldownUntil {
            if now < cooldownUntil {
                return false
            } else {
                rateCapCooldownUntil = nil
            }
        }

        let windowStart = now.addingTimeInterval(-config.rateCapWindowSeconds)
        restartTimestamps = restartTimestamps.filter { $0 >= windowStart }

        if restartTimestamps.count >= config.rateCapMaxRestarts {
            rateCapCooldownUntil = now.addingTimeInterval(config.rateCapCooldownSeconds)
            return false
        }

        restartTimestamps.append(now)
        return true
    }
}
