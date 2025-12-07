// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "DL4IIControl",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(
            name: "DL4IIControl",
            targets: ["DL4IIControl"]
        ),
    ],
    targets: [
        .executableTarget(
            name: "DL4IIControl",
            path: "DL4IIControl"
        ),
    ]
)
