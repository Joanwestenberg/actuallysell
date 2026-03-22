// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "ActuallySell",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "ActuallySellData",
            targets: ["ActuallySellData"]
        ),
    ],
    targets: [
        .target(
            name: "ActuallySellData",
            path: "ActuallySellData/Sources/ActuallySellData"
        ),
    ]
)
