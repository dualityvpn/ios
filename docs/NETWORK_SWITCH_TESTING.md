# On-Device Testing: WiFi ↔ Cellular Fast Reconnect (Phase 1)

This guide explains how to verify the Phase 1 network-switch reconnect fix on a **real
device**. It **cannot** be tested on the iOS Simulator — the Simulator has no WiFi/cellular
radios and never performs a handover, so `NWPathMonitor` never reports the interface change
we react to.

## What Phase 1 does

When the active network path changes meaningfully (e.g. WiFi drops and the device falls
back to cellular), the packet-tunnel provider now:

1. Detects the change via an `NWPathMonitor` running inside the tunnel extension.
2. Debounces the burst of path updates (1.0 s) so it restarts once, after the path settles.
3. Hard-stops the stack (tun2socks `quit()` + `LibXrayStopXray()`) — this immediately kills
   stale sockets bound to the dead interface instead of waiting for TCP timeouts.
4. Re-applies `setTunnelNetworkSettings` and restarts xray + tun2socks.

All of this is logged under the `netswitch` category so you can measure reconnect time.

> **Phase 2:** per-socket `IP_BOUND_IF` binding via libXray's dialer controller, so
> newly-dialed xray sockets bind directly to the new interface. The `LibXray` release the
> project links (`libxray-apple-1.7`) has it, and `XraySocketBinder` turns it on; see
> [PHASE2_LIBXRAY_SOCKET_BINDING.md](PHASE2_LIBXRAY_SOCKET_BINDING.md).

## Reproduce the handover

1. Install a build of the tunnel on a physical iPhone (a device with both WiFi and a
   cellular plan / eSIM with data).
2. Connect the VPN while on **WiFi**.
3. Start continuous traffic so you can see the interruption and recovery, e.g.:
   - a long-running `ping` (from a terminal app or a website), or
   - a large continuous download / a video stream, or
   - `https://fast.com` left running.
4. Force the handover. Any of these works:
   - Turn **WiFi off** in Settings (device falls back to cellular), or
   - Toggle **Airplane mode on then off** (cellular comes back), or
   - Walk out of WiFi range.
5. Observe that traffic resumes shortly after the switch. Toggle back to WiFi and repeat.

Do the same in reverse (cellular → WiFi) to confirm both directions.

## Read the logs (measure reconnect time)

The tunnel extension logs to the unified logging system under subsystem
`<APP_BUNDLE_ID>.DualityPacketTunnelProvider` (iOS) /
`...DualityPacketTunnelProviderMac` (macOS), category **`netswitch`**.

### Option A — `log stream` from a Mac (device attached)

```sh
log stream --level debug --style compact \
  --predicate 'subsystem BEGINSWITH "<APP_BUNDLE_ID>" AND category == "netswitch"'
```

Or filter by message text (works even if you don't know the exact subsystem):

```sh
log stream --level debug --style compact --predicate 'eventMessage CONTAINS "netpath:"'
```

### Option B — Console.app

1. Open **Console.app**, select the device in the sidebar.
2. In the search field type: `netpath:` (or add `category:netswitch`).
3. Start streaming, then perform the handover.

### The lines to grep — measuring the reconnect

Each handover produces this sequence (timestamps come from the log system):

```
netpath: change detected <old signature> -> <new signature>
netpath: debounced, restarting
netpath: stack stopped (Δt <ms> ms)
netpath: stack restarted (total Δt <ms> ms)
```

- **`netpath: change detected`** — the handover was noticed. Note its timestamp.
- **`netpath: debounced, restarting`** — fires ~1.0 s later (the debounce window).
- **`netpath: stack stopped (Δt N ms)`** — how long the teardown took.
- **`netpath: stack restarted (total Δt N ms)`** — **the headline number.** This is the
  full stop→re-apply-settings→start time. Grep for it:

```sh
log stream --predicate 'eventMessage CONTAINS "stack restarted"'
```

  The `total Δt` value is the app-side reconnect cost. Compare it to the *before* behaviour
  (old build with no `NWPathMonitor`, where a WiFi→cellular switch would hang until stale
  TCP connections timed out — often tens of seconds).

### Safety-valve log

If the network flaps rapidly, an anti-loop cap kicks in (more than 3 restarts within 20 s):

```
netpath: rate-cap backoff — <n> restarts in 20s, cooling down 30s
```

Restarts are suppressed for a 30 s cooldown. This is expected under pathological flapping,
not during a normal single handover.

## Tunable constants

Defined in `DualityVPNProvider.NetSwitch`
(`Packages/VPNService/Sources/VPNService/DualityVPNProvider.swift`):

| Constant | Default | Meaning |
|---|---|---|
| `debounceSeconds` | 1.0 s | Collapse a burst of path updates into one restart. |
| `rateCapMaxRestarts` | 3 | Max restarts allowed inside the window before backoff. |
| `rateCapWindowSeconds` | 20 s | Sliding window for counting restarts. |
| `rateCapCooldownSeconds` | 30 s | How long restarts are suppressed once the cap trips. |
