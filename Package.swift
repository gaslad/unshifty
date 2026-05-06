// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "Unshifty",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(
            name: "Unshifty",
            targets: ["Unshifty"]
        )
    ],
    targets: [
        .executableTarget(
            name: "Unshifty",
            exclude: ["LensOpticEffect.metal"],
            resources: [.process("Resources")]
        ),
        .testTarget(
            name: "UnshiftyTests",
            dependencies: ["Unshifty"]
        )
    ]
)
