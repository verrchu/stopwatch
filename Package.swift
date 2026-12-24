// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Stopwatch",
    platforms: [.macOS(.v26)],
    targets: [
        .executableTarget(name: "Stopwatch"),
        .testTarget(name: "StopwatchTests", dependencies: ["Stopwatch"]),
    ]
)
