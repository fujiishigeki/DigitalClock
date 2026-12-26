// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "DigitalClock",
    defaultLocalization: "en",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "DigitalClock", targets: ["DigitalClock"])
    ],
    targets: [
        .executableTarget(
            name: "DigitalClock",
            path: "Sources/DigitalClock",
            resources: [.process("Resources")]
        ),
        .testTarget(
            name: "DigitalClockTests",
            dependencies: ["DigitalClock"]
        )
    ]
)
