// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "fledge-plugin-loc",
    targets: [
        .executableTarget(
            name: "fledge-plugin-loc",
            path: "Sources"
        ),
    ]
)
