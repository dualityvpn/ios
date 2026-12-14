// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "VPNService",
    platforms: [
        .iOS(.v16),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "VPNService",
            targets: ["VPNService"]
        ),
    ],
    dependencies: [
        .package(path: "../CoreLayer"),
        .package(path:  "../Logger"),
        .package(url: "https://github.com/EbrahimTahernejad/Tun2SocksKit.git", from: "4.7.6")
    ],
    targets: [
        .target(name: "VPNService", dependencies: ["CoreLayer", "Logger", "LibXray", "Tun2SocksKit"]),
        .testTarget(
            name: "VPNServiceTests",
            dependencies: ["VPNService"],
            // The prebuilt LibXray Go framework references BSD resolver symbols
            // (res_9_ninit/nclose/nsearch) that aren't auto-linked when the package is
            // built for the macOS host test runner. This flag is test-target-only and
            // does not affect the iOS extension build.
            linkerSettings: [.linkedLibrary("resolv")]
        ),
        // v1.7 adds the Apple dialer controller (LibXrayRegisterDialerController) used by
        // XraySocketBinder for Phase 2 IP_BOUND_IF per-socket interface binding.
        .binaryTarget(name: "LibXray", url: "https://github.com/dualityvpn/artifacts/releases/download/libxray-apple-1.7/LibXray.xcframework.zip", checksum: "2663f6ee8a3ba693d0ab8af70060751fdcab96155e96802bf0ccc719812c20ba")
    ]
)
