// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "SceneMessenger",
    platforms: [
        .macOS(.v14),
    ],
    products: [
        .library(
            name: "SceneMessenger",
            targets: ["SceneMessenger"]
        ),
    ],
    targets: [
        .target(
            name: "SceneMessenger",
            swiftSettings: [
                .enableUpcomingFeature("ExistentialAny"),
            ]
        ),
    ]
)
