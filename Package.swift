// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "fledge-plugin-loc",
    targets: [
        .target(
            name: "LocLib",
            path: "Sources/LocLib"
        ),
        .executableTarget(
            name: "fledge-plugin-loc",
            dependencies: ["LocLib"],
            path: "Sources",
            exclude: ["LocLib"]
        ),
        .testTarget(
            name: "LocTests",
            dependencies: ["LocLib"],
            path: "Tests"
        ),
    ]
)
