// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "PulseWrappers",
    platforms: [
        .iOS(.v15),
        .macOS(.v12),
        .tvOS(.v15),
        .watchOS(.v8)
    ],
    products: [
        .library(
            name: "PulseWrappers",
            targets: ["PulseWrappers"]
        )
    ],
    targets: [
        .target(
            name: "PulseWrappers",
            dependencies: []
        ),
        .testTarget(
            name: "PulseWrappersTests",
            dependencies: ["PulseWrappers"]
        )
    ]
)
