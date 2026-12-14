// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "NetworkLayer",
    platforms: [
        .iOS(.v16),
        .macOS(.v13)
    ],
    products: [
        .library(
            name: "NetworkLayer",
            type: .dynamic,
            targets: ["NetworkLayer"]),
    ],
    dependencies: [
        .package(url: "https://github.com/samiyr/SwiftyPing.git", branch: "master")
    ],
    targets: [
        .target(name: "NetworkLayer", dependencies: [.product(name: "SwiftyPing", package: "SwiftyPing")])
    ]
)
