// swift-tools-version: 6.2
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "EmergencyKit",
    platforms: [
        .iOS(.v12),
        .macOS(.v13),
    ],
    products: [
        .library(
            name: "EmergencyKit",
            targets: ["EmergencyKit"]
        ),
    ],
    targets: [
        .target(
            name: "EmergencyKit",
            resources: [
                .process("Resources")
            ]
        ),
        .testTarget(
            name: "EmergencyKitTests",
            dependencies: ["EmergencyKit"]
        ),
    ]
)
