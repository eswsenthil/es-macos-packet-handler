// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "SenPacketHandler",
    platforms: [.macOS(.v26)],
    products: [
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(
            name: "SenPacketHandler",
            targets: ["SenPacketHandler"]
        ),
    ],
    dependencies: [
        .package(name: "SenSequenceNumberGenerator", path: "../es-apple-sen-sequence-number-generator"),
        .package(name: "SnefPacketProviderXpc", path: "../es-mac-snef-packet-provider-xpc")
//        Package.Dependency.package(name: "SenAppleDHCP", path: "../es-macos-senappledhcp")
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "SenPacketHandler",
            dependencies: [
                .product(name: "SenSequenceNumberGenerator", package: "SenSequenceNumberGenerator"),
                .product(name: "SnefPacketProviderXpc", package: "SnefPacketProviderXpc"),
//                Target.Dependency.product(name: "SenAppleDHCP", package: "SenAppleDHCP")
            ],
//            publicHeadersPath: "include",
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency"),
            ],
        ),
        .testTarget(
            name: "SenPacketHandlerTests",
            dependencies: ["SenPacketHandler"],
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency"),
            ],
        ),
    ]
)
