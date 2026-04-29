// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "LookLensTeleprompter",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(
            name: "LookLensTeleprompter",
            targets: ["LookLensTeleprompter"]
        )
    ],
    targets: [
        .executableTarget(
            name: "LookLensTeleprompter"
        ),
        .testTarget(
            name: "LookLensTeleprompterTests",
            dependencies: ["LookLensTeleprompter"]
        )
    ]
)
