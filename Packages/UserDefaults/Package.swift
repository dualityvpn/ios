// swift-tools-version:5.9

import PackageDescription

let package = Package(
    name: "UserDefaults",
    platforms: [
        .iOS(.v16),
        .macOS(.v13)
    ],
    products: [
        .library(
            name: "UserDefaults",
            targets: ["UserDefaults"]
        ),
    ],
    dependencies: [
        .package(path: "../CoreLayer")
    ],
    targets: [
        .target(name: "UserDefaults", dependencies: ["CoreLayer"])
    ]
)
