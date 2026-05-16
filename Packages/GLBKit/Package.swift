// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "GLBKit",
    platforms: [
        .macOS(.v26)
    ],
    products: [
        .library(name: "GLBKit", targets: ["GLBKit"])
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-collections.git", from: "1.1.0")
    ],
    targets: [
        .target(
            name: "GLBKit",
            dependencies: [
                .product(name: "OrderedCollections", package: "swift-collections")
            ]
        ),
        .testTarget(
            name: "GLBKitTests",
            dependencies: ["GLBKit"]
        )
    ]
)
