// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "VestireCore",
    defaultLocalization: "de",
    // macOS is listed only so the tests can run with `swift test` in CI.
    platforms: [.iOS(.v26), .macOS(.v26)],
    products: [
        .library(name: "VestireCore", targets: ["VestireCore"])
    ],
    targets: [
        .target(name: "VestireCore"),
        .testTarget(name: "VestireCoreTests", dependencies: ["VestireCore"])
    ]
)
