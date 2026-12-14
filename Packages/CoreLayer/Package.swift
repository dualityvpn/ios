// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "CoreLayer",
    platforms: [
        .iOS(.v16),
        .macOS(.v13)
    ],
    products: [
        .library(
            name: "CoreLayer",
            type: .dynamic,
            targets: ["CoreLayer"]),
    ],
    dependencies: [
    ],
    targets: [
        .target(name: "CoreLayer")
    ]
)
