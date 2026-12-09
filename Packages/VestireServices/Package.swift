// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "VestireServices",
    defaultLocalization: "de",
    // macOS is listed only so the tests can run with `swift test` in CI.
    platforms: [.iOS(.v26), .macOS(.v26)],
    products: [
        .library(name: "VestireServices", targets: ["VestireServices"])
    ],
    dependencies: [
        .package(path: "../VestireCore")
    ],
    targets: [
        .target(name: "VestireServices", dependencies: ["VestireCore"]),
        .testTarget(
            name: "VestireServicesTests",
            dependencies: ["VestireServices"],
            resources: [.copy("Fixtures")]
        )
    ]
)
