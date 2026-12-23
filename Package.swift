// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "TimeTracker",
    platforms: [.macOS(.v26)],
    targets: [
        .executableTarget(name: "TimeTracker"),
        .testTarget(name: "TimeTrackerTests", dependencies: ["TimeTracker"]),
    ]
)
