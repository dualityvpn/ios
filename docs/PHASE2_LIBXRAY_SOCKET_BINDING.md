# Phase 2 — iOS per-socket interface binding (IP_BOUND_IF)

This is the library-side (Go) half of the WiFi↔cellular fast-reconnect fix. It is built
into the `LibXray.xcframework` we link; the Swift half (`XraySocketBinder`) then activates
it. **This recipe has been built and validated end-to-end** (see "Validation" below).

## Why this is needed

Phase 1 restarts xray+tun2socks on a network handover. But when the freshly-restarted
xray re-dials the server, its new TCP/UDP sockets are **not pinned to the now-active
interface** — iOS may still try to egress over the dead WiFi route, so traffic hangs.
Binding every dialed socket to the active interface index via
`setsockopt(fd, IP_BOUND_IF, …)` fixes this. It is the
direct analogue of our **Android** app's `VpnService.protect(fd)` via a `DialerController`.

## The library gap

Our `LibXray.xcframework` is built from `<owner>/libXray` (a fork of `XTLS/libXray`).
The built zip is published as a release asset of
[dualityvpn/artifacts](https://github.com/dualityvpn/artifacts) (release `libxray-apple-1.7`),
and `Packages/VPNService/Package.swift` downloads it from there.
The dialer controller is gated to Android by explicit build tags:
- `controller/controller_android.go` — `//go:build android` — the low-level
  `RegisterDialerController(func(fd uintptr))`.
- `android_wrapper.go` — `//go:build android` — the gomobile-facing `DialerController`
  interface + `RegisterDialerController(controller DialerController)`.

So the iOS/macOS gomobile build (`gomobile bind -target ios,iossimulator,macos,maccatalyst`)
exposes neither. The fix makes the **same** controllers available on darwin.

## The patch (2 new files, no changes to existing files)

`controller/controller_apple.go`:

```go
//go:build darwin

package controller

import (
	"syscall"

	xinternet "github.com/xtls/xray-core/transport/internet"
)

func RegisterDialerController(controller func(fd uintptr)) {
	xinternet.RegisterDialerController(func(network, address string, conn syscall.RawConn) error {
		return conn.Control(controller)
	})
}

func RegisterListenerController(controller func(fd uintptr)) {
	xinternet.RegisterListenerController(func(network, address string, conn syscall.RawConn) error {
		return conn.Control(controller)
	})
}
```

`apple_wrapper.go` (repo root; gomobile-facing). Note: DNS on Apple builds is handled by
`dns_wrapper.go` (`//go:build !android`), so this wrapper adds ONLY the controllers — it
must not redefine `InitDns`/`ResetDns`:

```go
//go:build darwin

package libXray

import (
	c "github.com/xtls/libxray/controller"
)

type DialerController interface {
	ProtectFd(int) bool
}

func RegisterDialerController(controller DialerController) {
	c.RegisterDialerController(func(fd uintptr) {
		controller.ProtectFd(int(fd))
	})
}

func RegisterListenerController(controller DialerController) {
	c.RegisterListenerController(func(fd uintptr) {
		controller.ProtectFd(int(fd))
	})
}
```

`internet.RegisterDialerController` lives in xray-core `transport/internet/system_dialer.go`
with **no build tag** (the "depends on xray:api:beta" comment is stale) — no special build
tag is required.

## Rebuild the xcframework

```sh
git clone https://github.com/<owner>/libXray.git && cd libXray
# add the two files above
go get golang.org/x/mobile/bind
go get golang.org/x/mobile/cmd/gomobile
gomobile init
gomobile bind -target ios,iossimulator,macos -iosversion 15.0   # add maccatalyst if needed
# → produces LibXray.xcframework (ios-arm64, ios-arm64_x86_64-simulator, macos-arm64_x86_64)
```

Notes:
- xray-core (v1.250831.0) requires **Go ≥ 1.25**; the toolchain auto-switches via the
  `go` directive. Have a recent Go + Xcode installed.
- After building, verify the export exists:
  `grep LibXrayRegisterDialerController LibXray.xcframework/ios-arm64/.../Headers/LibXray.objc.h`
  — you should see
  `FOUNDATION_EXPORT void LibXrayRegisterDialerController(id<LibXrayDialerController>)`
  and `@protocol LibXrayDialerController <NSObject> - (BOOL)protectFd:(long)p0;`.

## Publish + point Package.swift at it

```sh
ditto -c -k --sequesterRsrc --keepParent LibXray.xcframework LibXray.xcframework.zip
swift package compute-checksum LibXray.xcframework.zip
gh release create libxray-apple-1.7 LibXray.xcframework.zip --repo dualityvpn/artifacts --title libxray-apple-1.7
```

Then in `Packages/VPNService/Package.swift`, bump the binary target:

```swift
.binaryTarget(
    name: "LibXray",
    url: "https://github.com/dualityvpn/artifacts/releases/download/libxray-apple-1.7/LibXray.xcframework.zip",
    checksum: "<output of swift package compute-checksum>")
```

No other Swift change is needed — `XraySocketBinder.registerIfAvailable()` resolves
`LibXrayRegisterDialerController` via `dlsym` and activates automatically. On device you'll
see `netpath: socket-bind ACTIVE` (instead of `UNAVAILABLE`) in the "netswitch" logs.

## Validation (done on 2026-08-10)

This exact patch was applied to a clone of `<owner>/libXray`, built via the steps
above, and the resulting xcframework was linked into VPNService via a local `path:` binary
target:
- **Rebuilt header** exports `void LibXrayRegisterDialerController(id<LibXrayDialerController>)`
  + the `LibXrayDialerController` protocol with `- (BOOL)protectFd:(long)`.
- **iOS extension** (`DualityPacketTunnelProvider`) → BUILD SUCCEEDED against the rebuilt
  framework.
- **Unit tests** 5/5 pass, including a real `registerIfAvailable()` against the present
  symbol (no crash) and a `dlsym` probe printing
  `LibXrayRegisterDialerController PRESENT — Phase 2 framework linked`, plus a real
  `IP_BOUND_IF` socket-bind read-back on `lo0`.
- Building against the real symbol surfaced and fixed one bug: the gomobile export returns
  **void**, so the Swift `@convention(c)` fn type is `-> Void` (an `NSString` return
  crashed with an unrecognized selector).

Reference (built-and-checksummed sample artifact from the validation build):
`swift package compute-checksum` → `2663f6ee8a3ba693d0ab8af70060751fdcab96155e96802bf0ccc719812c20ba`
(the checksum of the zip in release `libxray-apple-1.7` of dualityvpn/artifacts, pinned in
`Packages/VPNService/Package.swift`; a new build has its own checksum).
