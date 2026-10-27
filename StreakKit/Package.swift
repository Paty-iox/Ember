// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "StreakKit",
    platforms: [.watchOS("11.0"), .iOS("17.0"), .macOS("14.0")],
    products: [
        .library(name: "StreakKit", targets: ["StreakKit"])
    ],
    targets: [
        .target(name: "StreakKit"),
        .testTarget(name: "StreakKitTests", dependencies: ["StreakKit"])
    ]
)
