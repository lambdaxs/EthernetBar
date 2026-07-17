// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "EthernetBar",
    platforms: [.macOS(.v13)],
    products: [
        .executable(name: "EthernetBar", targets: ["EthernetBar"])
    ],
    targets: [
        .target(
            name: "CEthernetLink",
            publicHeadersPath: "include"
        ),
        .executableTarget(
            name: "EthernetBar",
            dependencies: ["CEthernetLink"],
            linkerSettings: [
                .linkedFramework("SystemConfiguration"),
                .linkedFramework("ServiceManagement")
            ]
        ),
        .testTarget(name: "EthernetBarTests", dependencies: ["EthernetBar"])
    ]
)
