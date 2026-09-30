// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "WorldClock",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "WorldClockKit", targets: ["WorldClockKit"]),
        .executable(name: "WorldClock", targets: ["WorldClock"])
    ],
    targets: [
        .target(name: "WorldClockKit", path: "Sources/WorldClockKit"),
        .executableTarget(name: "WorldClock", dependencies: ["WorldClockKit"], path: "Sources/WorldClock"),
        .testTarget(name: "WorldClockTests", dependencies: ["WorldClockKit"], path: "Tests/WorldClockTests")
    ]
)
