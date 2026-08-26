// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "PastemeLite",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "pasteme-lite", targets: ["PastemeLite"])
    ],
    targets: [
        .executableTarget(
            name: "PastemeLite",
            path: "Sources"
        )
    ]
)
