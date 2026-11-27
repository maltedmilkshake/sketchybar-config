// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "BarGradient",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(
            name: "bar-gradient",
            targets: ["BarGradient"]
        )
    ],
    targets: [
        .executableTarget(
            name: "BarGradient"
        )
    ]
)